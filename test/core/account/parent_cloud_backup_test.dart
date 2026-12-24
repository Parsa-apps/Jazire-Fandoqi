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
