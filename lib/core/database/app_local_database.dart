import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_boxes.dart';

class AppLocalDatabase {
  const AppLocalDatabase({
    required this.secureStorage,
    required this.membersBox,
    required this.contributionsBox,
    required this.loansBox,
    required this.repaymentsBox,
    required this.meetingsBox,
    required this.attendancesBox,
    required this.finesBox,
  });

  static const _hiveEncryptionKey = 'poillissime_hive_key';

  final FlutterSecureStorage secureStorage;
  final Box membersBox;
  final Box contributionsBox;
  final Box loansBox;
  final Box repaymentsBox;
  final Box meetingsBox;
  final Box attendancesBox;
  final Box finesBox;

  static Future<AppLocalDatabase> open({
    FlutterSecureStorage? secureStorage,
  }) async {
    final storage = secureStorage ?? const FlutterSecureStorage();
    await Hive.initFlutter();

    final encryptionKey = await _readOrCreateEncryptionKey(storage);
    final cipher = HiveAesCipher(encryptionKey);

    final membersBox = await Hive.openBox(
      AppBoxes.members,
      encryptionCipher: cipher,
    );
    final contributionsBox = await Hive.openBox(
      AppBoxes.contributions,
      encryptionCipher: cipher,
    );
    final loansBox = await Hive.openBox(
      AppBoxes.loans,
      encryptionCipher: cipher,
    );
    final repaymentsBox = await Hive.openBox(
      AppBoxes.repayments,
      encryptionCipher: cipher,
    );
    final meetingsBox = await Hive.openBox(
      AppBoxes.meetings,
      encryptionCipher: cipher,
    );
    final attendancesBox = await Hive.openBox(
      AppBoxes.attendances,
      encryptionCipher: cipher,
    );
    final finesBox = await Hive.openBox(
      AppBoxes.fines,
      encryptionCipher: cipher,
    );

    return AppLocalDatabase(
      secureStorage: storage,
      membersBox: membersBox,
      contributionsBox: contributionsBox,
      loansBox: loansBox,
      repaymentsBox: repaymentsBox,
      meetingsBox: meetingsBox,
      attendancesBox: attendancesBox,
      finesBox: finesBox,
    );
  }

  static Future<List<int>> _readOrCreateEncryptionKey(
    FlutterSecureStorage storage,
  ) async {
    final storedKey = await storage.read(key: _hiveEncryptionKey);
    if (storedKey != null) {
      return base64Url.decode(storedKey);
    }

    final key = Hive.generateSecureKey();
    await storage.write(key: _hiveEncryptionKey, value: base64UrlEncode(key));
    return key;
  }

  Future<void> close() async {
    await Future.wait([
      membersBox.close(),
      contributionsBox.close(),
      loansBox.close(),
      repaymentsBox.close(),
      meetingsBox.close(),
      attendancesBox.close(),
      finesBox.close(),
    ]);
  }
}
