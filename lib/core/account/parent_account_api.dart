import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../security/secure_store.dart';

/// Only the dedicated Fandoqi service is accepted. A missing or wrongly
/// privileged key cannot activate this feature. No requests occur during play.
class ParentAccountApi {
  ParentAccountApi({http.Client? client, String? anonKey})
      : _client = client ?? http.Client(),
        _anonKey = anonKey ?? publicKey;

  static const publicKey = String.fromEnvironment('FANDOQI_PARENT_ANON_KEY');
  static const _base = 'https://parsa-apps.ir/fandoqi-api';
  static const _redirect = 'https://parsa-apps.ir/fandoqi-account/';
  static const _refreshKey = 'fandoqi_parent_refresh_v1';
  static const _maxResponse = 2 * 1024 * 1024;
  static const _secureChannel = MethodChannel('kudake_iran/secure_store');

  final http.Client _client;
  final String _anonKey;
  ParentSession? session;

  static bool validPublicKey(String key) {
    try {
      final parts = key.split('.');
      if (parts.length != 3 || parts.any((part) => part.isEmpty)) return false;
      final decoded = jsonDecode(utf8.decode(base64Url.decode(
        base64Url.normalize(parts[1]),
      )));
      return decoded is Map &&
          decoded['role'] == 'anon' &&
          decoded['iss'] == 'fandoqi-parent-auth';
    } catch (_) {
      return false;
    }
  }

  static bool get configured => validPublicKey(publicKey);

  Future<bool> _canPersist() async {
    // Older Android devices retain a session in memory only. Never write an
    // account refresh token through the legacy obfuscated store.
    try {
      return await _secureChannel.invokeMethod<bool>('hasStrongStorage').timeout(const Duration(seconds: 2), onTimeout: () => false) ==
          true;
    } catch (_) {
      return false;
    }
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? payload,
    String? bearer,
    Map<String, String>? headers,
  }) async {
    if (!validPublicKey(_anonKey)) {
      throw const ParentAccountError('سرویس حساب هنوز آماده نیست.');
    }
    final uri = Uri.parse('$_base$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..followRedirects = false
      ..headers.addAll({
        'apikey': _anonKey,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${bearer ?? _anonKey}',
        ...?headers,
      });
    if (payload != null) request.body = jsonEncode(payload);
    try {
      final response = await _client.send(request).timeout(
        const Duration(seconds: 15),
      );
      final bytes = <int>[];
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 15),
      )) {
        bytes.addAll(chunk);
        if (bytes.length > _maxResponse) {
          throw const ParentAccountError('پاسخ سرور نامعتبر است.');
        }
      }
      final data = bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final code = data is Map ? data['error_code'] : null;
        final message = switch (code) {
          'email_not_confirmed' => 'اول لینک تأیید ایمیل را باز کنید.',
          'invalid_credentials' => 'ایمیل یا رمز عبور درست نیست.',
          'weak_password' => 'رمز عبور قوی‌تری انتخاب کنید.',
          'over_email_send_rate_limit' => 'کمی صبر کنید و دوباره درخواست دهید.',
          _ => response.statusCode == 429
              ? 'درخواست‌های زیادی ثبت شده؛ چند دقیقه صبر کنید.'
              : 'درخواست انجام نشد. دوباره تلاش کنید.',
        };
        throw ParentAccountError(message, status: response.statusCode);
      }
      return data;
    } on ParentAccountError {
      rethrow;
    } catch (_) {
      throw const ParentAccountError('اتصال به سرویس حساب برقرار نشد.');
    }
  }

  Future<void> signup(String email, String password) async {
    final result = await _request('POST', '/auth/v1/signup',
        query: {'redirect_to': _redirect},
        payload: {'email': email.trim(), 'password': password});
    // Confirmation is mandatory. Never use a token issued before it.
    if (result is! Map ||
        result['access_token'] != null ||
        result['session'] != null) {
      throw const ParentAccountError('تنظیمات تأیید ایمیل نیاز به بررسی دارد.');
    }
  }

  Future<void> resend(String email) async {
    await _request('POST', '/auth/v1/resend',
        query: {'redirect_to': _redirect},
        payload: {'type': 'signup', 'email': email.trim()});
  }

  Future<void> recover(String email) async {
    await _request('POST', '/auth/v1/recover',
        query: {'redirect_to': _redirect},
        payload: {'email': email.trim()});
  }

  Future<ParentSession> _parseSession(dynamic result) async {
    if (result is! Map ||
        result['access_token'] is! String ||
        result['refresh_token'] is! String ||
        result['user'] is! Map) {
      throw const ParentAccountError('پاسخ ورود نامعتبر است.');
    }
    final user = result['user'] as Map;
    if (user['email_confirmed_at'] == null ||
        user['id'] is! String ||
        user['email'] is! String) {
      throw const ParentAccountError('اول ایمیل حساب را تأیید کنید.');
    }
    return ParentSession(
      id: user['id'] as String,
      email: user['email'] as String,
      accessToken: result['access_token'] as String,
      refreshToken: result['refresh_token'] as String,
    );
  }

  Future<void> _remember(ParentSession next) async {
    session = next;
    if (await _canPersist()) {
      await SecureStore.write(_refreshKey, next.refreshToken).timeout(const Duration(seconds: 2), onTimeout: () {});
    }
  }

  Future<void> signIn(String email, String password) async {
    final data = await _request('POST', '/auth/v1/token',
        query: {'grant_type': 'password'},
        payload: {'email': email.trim(), 'password': password});
    await _remember(await _parseSession(data));
  }

  Future<void> restore() async {
    if (session != null || !await _canPersist()) return;
    final token = await SecureStore.read(_refreshKey).timeout(const Duration(seconds: 2), onTimeout: () => null);
    if (token == null || token.isEmpty) return;
    try {
      final data = await _request('POST', '/auth/v1/token',
          query: {'grant_type': 'refresh_token'},
          payload: {'refresh_token': token});
      await _remember(await _parseSession(data));
    } on ParentAccountError catch (error) {
      if (error.status == 400 || error.status == 401) {
        await SecureStore.delete(_refreshKey).timeout(const Duration(seconds: 2), onTimeout: () {});
        return;
      }
      rethrow;
    }
  }

  Future<void> _refresh() async {
    final current = session;
    if (current == null) throw const ParentAccountError('ابتدا وارد حساب شوید.');
    final data = await _request('POST', '/auth/v1/token',
        query: {'grant_type': 'refresh_token'},
        payload: {'refresh_token': current.refreshToken});
    final next = await _parseSession(data);
    if (next.id != current.id) {
      throw const ParentAccountError('پاسخ حساب نامعتبر است.');
    }
    await _remember(next);
  }

  Future<dynamic> _authenticated(
    String method, String path, {
    Object? payload,
    Map<String, String>? query,
    Map<String, String>? headers,
  }) async {
    final current = session;
    if (current == null) throw const ParentAccountError('ابتدا وارد حساب شوید.');
    try {
      return await _request(method, path, payload: payload, query: query,
          bearer: current.accessToken, headers: headers);
    } on ParentAccountError catch (error) {
      if (error.status != 401) rethrow;
      await _refresh();
      return _request(method, path, payload: payload, query: query,
          bearer: session!.accessToken, headers: headers);
    }
  }

  Future<void> logout() async {
    try {
      if (session != null) {
        await _authenticated('POST', '/auth/v1/logout',
            query: {'scope': 'local'});
      }
    } finally {
      session = null;
      await SecureStore.delete(_refreshKey).timeout(const Duration(seconds: 2), onTimeout: () {});
    }
  }

  Future<Map<String, dynamic>?> readBackup() async {
    final rows = await _authenticated('GET', '/rest/v1/parent_backups',
        query: {'select': 'encrypted,updated_at', 'limit': '1'});
    if (rows is! List) {
      throw const ParentAccountError('پاسخ پشتیبان نامعتبر است.');
    }
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.single as Map);
  }

  Future<void> writeBackup(Map<String, Object?> encrypted) async {
    final current = session;
    if (current == null) throw const ParentAccountError('ابتدا وارد حساب شوید.');
    await _authenticated('POST', '/rest/v1/parent_backups',
        query: {'on_conflict': 'user_id'},
        headers: {'Prefer': 'resolution=merge-duplicates,return=minimal'},
        payload: {
          'user_id': current.id,
          'encrypted': encrypted,
        });
  }

  Future<void> deleteBackup() async {
    final current = session;
    if (current == null) throw const ParentAccountError('ابتدا وارد حساب شوید.');
    await _authenticated('DELETE', '/rest/v1/parent_backups',
        query: {'user_id': 'eq.${current.id}'});
  }

  Future<void> deleteAccount(String password) async {
    final current = session;
    if (current == null) throw const ParentAccountError('ابتدا وارد حساب شوید.');
    final data = await _request('POST', '/auth/v1/token',
        query: {'grant_type': 'password'},
        payload: {'email': current.email, 'password': password});
    final verified = await _parseSession(data);
    if (verified.id != current.id) {
      throw const ParentAccountError('حساب کاربری مطابقت ندارد.');
    }
    await _request('POST', '/rest/v1/rpc/delete_parent_account',
        bearer: verified.accessToken, payload: <String, Object?>{});
    session = null;
    await SecureStore.delete(_refreshKey).timeout(const Duration(seconds: 2), onTimeout: () {});
  }

  void close() => _client.close();
}

class ParentSession {
  const ParentSession({
    required this.id,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
  });
  final String id;
  final String email;
  final String accessToken;
  final String refreshToken;
}

class ParentAccountError implements Exception {
  const ParentAccountError(this.message, {this.status});
  final String message;
  final int? status;
  @override
  String toString() => message;
}
