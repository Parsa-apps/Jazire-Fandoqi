import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jazireh_fandoghi/core/account/parent_cloud_backup.dart';
import 'package:jazireh_fandoghi/core/game_data.dart';
import 'package:jazireh_fandoghi/core/growth/growth_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    GameData.resetForTesting();
    GrowthStore.resetForTesting();
  });

  test('backup only contains child profiles, not account, PIN or receipts', () {
    GameData.updateProfile(name:'TestChild', avatarIcon:'😊');
    final data=ParentCloudBackup.snapshot();
    expect(jsonEncode(data), contains('TestChild'));
    expect(jsonEncode(data), isNot(contains('parentPinHash')));
    expect(jsonEncode(data), isNot(contains('receipt')));
  });

  test('restoring profiles keeps device parent PIN and restores each child', () async {
    GameData.updateProfile(name: 'First', avatarIcon: '😊', age: 6);
    GameData.stars = 23;
    GrowthStore.activeSiblingId = 'one';
    GrowthStore.siblings = [
      {'id':'one', 'name':'First', 'age':6, 'avatar':'😊'},
      {'id':'two', 'name':'Second', 'age':7, 'avatar':'🐿️'},
    ];
    GrowthStore.siblingSnapshots = {
      'two': {'childName':'Second', 'childAge':7, 'stars':12},
    };
    final data = ParentCloudBackup.snapshot();
    GameData.parentPinHash = 'device-only-pin-hash';
    GameData.stars = 0;
    GrowthStore.siblings = [];
    await ParentCloudBackup.restore(data);
    expect(GameData.parentPinHash, 'device-only-pin-hash');
    expect(GameData.childName, 'First');
    expect(GameData.stars, 23);
    expect(GrowthStore.siblings.length, 2);
    expect(GrowthStore.siblingSnapshots['two']?['stars'], 12);
  });

  test('strong passphrase required; ciphertext is private and authentic',
      () async {
    GameData.updateProfile(name:'TestChild', avatarIcon:'😊');
    final data=ParentCloudBackup.snapshot();
    final sealed=await ParentCloudBackup.encrypt(data,'strong backup phrase #123');
    expect(jsonEncode(sealed), isNot(contains('TestChild')));
    expect(ParentCloudBackup.validPassphrase('1234'), isFalse);
    final opened=await ParentCloudBackup.decrypt(sealed,'strong backup phrase #123');
    expect(jsonEncode(opened), contains('TestChild'));
    await expectLater(ParentCloudBackup.decrypt(sealed,'a totally wrong phrase'), throwsA(anything));
  }, timeout: const Timeout(Duration(minutes: 2)));
}
