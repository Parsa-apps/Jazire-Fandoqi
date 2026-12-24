import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../game_data.dart';
import '../growth/growth_store.dart';

/// Explicit, end-to-end encrypted backup. The server sees only a ciphertext
/// envelope, never a child's nickname, age, progress, PIN or purchase proof.
class ParentCloudBackup {
  static const _iterations = 600000;
  static const _maxPlainBytes = 768 * 1024;
  static final _random = Random.secure();

  static Map<String, Object?> snapshot() {
    final active = GrowthStore.activeSiblingId;
    final profiles = <Map<String, Object?>>[];
    final snapshots = <String, Object?>{};
    for (final p in GrowthStore.siblings) {
      final id = p['id'];
      if (id is! String) continue;
      profiles.add({
        'id': id,
        'name': id == active ? GameData.childName : p['name'],
        'age': id == active ? GameData.childAge : p['age'],
        'avatar': id == active ? GameData.avatar : p['avatar'],
      });
      snapshots[id] = _safeProgress(id == active
          ? GameData.exportChildProgress()
          : GrowthStore.siblingSnapshots[id] ?? {});
    }
    if (profiles.isEmpty) {
      profiles.add({
        'id': active,
        'name': GameData.childName,
        'age': GameData.childAge,
        'avatar': GameData.avatar,
      });
      snapshots[active] = _safeProgress(GameData.exportChildProgress());
    }
    return {'version': 1, 'active': active, 'profiles': profiles,
      'progress': snapshots};
  }

  static Map<String, Object?> _safeProgress(Map<String, Object?> data) {
    final allowed = GameData.exportChildProgress().keys.toSet()
      ..removeAll({'aiBuddy', 'appRated'});
    return {for (final entry in data.entries)
      if (allowed.contains(entry.key)) entry.key: entry.value};
  }

  static bool validPassphrase(String value) =>
      value.runes.length >= 12 && value.runes.length <= 128;

  static Future<Map<String, Object?>> encrypt(
      Map<String, Object?> data, String passphrase) async {
    if (!validPassphrase(passphrase)) throw const FormatException('passphrase');
    final clear = utf8.encode(jsonEncode(data));
    if (clear.length > _maxPlainBytes) throw const FormatException('size');
    return Isolate.run(() async {
      final salt = List<int>.generate(16, (_) => _random.nextInt(256));
      final key = await _derive(passphrase, salt);
      final algorithm = AesGcm.with256bits();
      final box = await algorithm.encrypt(clear, secretKey: key,
          nonce: algorithm.newNonce(), aad: utf8.encode('fandoqi-parent-backup-v1'));
      return <String, Object?>{
        'v': 1, 'salt': base64Encode(salt),
        'nonce': base64Encode(box.nonce), 'mac': base64Encode(box.mac.bytes),
        'ciphertext': base64Encode(box.cipherText),
      };
    });
  }

  static Future<Map<String, Object?>> decrypt(
      Map<String, dynamic> envelope, String passphrase) async {
    if (!validPassphrase(passphrase) || envelope['v'] != 1) {
      throw const FormatException('backup');
    }
    final encoded = envelope['ciphertext'];
    if (encoded is! String || encoded.length > _maxPlainBytes * 2) {
      throw const FormatException('size');
    }
    final clear = await Isolate.run(() async {
      final salt = base64Decode(envelope['salt'] as String);
      final nonce = base64Decode(envelope['nonce'] as String);
      final mac = base64Decode(envelope['mac'] as String);
      final cipher = base64Decode(encoded);
      if (salt.length != 16 || nonce.length != 12 || mac.length != 16 ||
          cipher.length > _maxPlainBytes) throw const FormatException('backup');
      final key = await _derive(passphrase, salt);
      return AesGcm.with256bits().decrypt(
          SecretBox(cipher, nonce: nonce, mac: Mac(mac)),
          secretKey: key, aad: utf8.encode('fandoqi-parent-backup-v1'));
    });
    final parsed = jsonDecode(utf8.decode(clear));
    return _validate(parsed);
  }

  static Future<SecretKey> _derive(String passphrase, List<int> salt) =>
      Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: _iterations, bits: 256)
          .deriveKeyFromPassword(password: passphrase, nonce: salt);

  static Map<String, Object?> _validate(dynamic data) {
    if (data is! Map || data['version'] != 1 || data['active'] is! String ||
        data['profiles'] is! List || data['progress'] is! Map) {
      throw const FormatException('backup');
    }
    final active = data['active'] as String;
    final rawProfiles = data['profiles'] as List;
    final rawProgress = data['progress'] as Map;
    if (rawProfiles.isEmpty || rawProfiles.length > 3) {
      throw const FormatException('profiles');
    }
    final profiles = <Map<String, Object?>>[];
    final progress = <String, Map<String, Object?>>{};
    final seen = <String>{};
    for (final p in rawProfiles) {
      if (p is! Map) throw const FormatException('profile');
      final id = p['id'];
      final name = p['name'];
      final age = p['age'];
      final avatar = p['avatar'];
      if (id is! String || !RegExp(r'^[A-Za-z0-9_-]{1,48}$').hasMatch(id) ||
          !seen.add(id) || name is! String || name.length > 80 ||
          age is! int || age < 3 || age > 12 ||
          avatar is! String || avatar.length > 256) {
        throw const FormatException('profile');
      }
      final snap = rawProgress[id];
      if (snap is! Map) throw const FormatException('progress');
      profiles.add({'id': id, 'name': name, 'age': age, 'avatar': avatar});
      progress[id] = _safeProgress(Map<String, Object?>.from(snap));
    }
    if (!seen.contains(active)) throw const FormatException('profile');
    return {'version': 1, 'active': active, 'profiles': profiles,
      'progress': progress};
  }

  /// The UI must ask the adult before replacing local progress. Account and
  /// entitlement data, PIN, and parent restrictions never come from the cloud.
  static Future<void> restore(Map<String, Object?> data) async {
    final safe = _validate(data);
    final old = _validate(snapshot());
    await GameData.save();
    try {
      await _apply(safe);
    } catch (_) {
      await _apply(old);
      rethrow;
    }
  }

  static Future<void> _apply(Map<String, Object?> data) async {
    final active = data['active'] as String;
    final profiles = (data['profiles'] as List)
        .map((p) => Map<String, Object?>.from(p as Map)).toList();
    final progress = (data['progress'] as Map).map((id, p) =>
        MapEntry(id as String, Map<String, Object?>.from(p as Map)));
    GrowthStore.siblings = profiles;
    GrowthStore.siblingSnapshots = progress;
    GrowthStore.activeSiblingId = active;
    final meta = profiles.firstWhere((p) => p['id'] == active);
    GameData.resetChildProgressKeepingParent();
    GameData.importChildProgress(progress[active]!);
    GameData.updateProfile(name: meta['name'] as String,
        avatarIcon: meta['avatar'] as String);
    GameData.childAge = meta['age'] as int;
    GrowthStore.changes.bump();
    await GameData.save();
    await GrowthStore.save();
  }
}
