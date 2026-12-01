import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';

import '../utils/constants.dart';

class EncryptionService {
  static const _storage = FlutterSecureStorage();

  static Future<List<int>> getEncryptionKey() async {
    final saved = await _storage.read(key: AppConstants.encryptionKeyName);
    if (saved != null) {
      return base64Url.decode(saved);
    }
    final key = Hive.generateSecureKey();
    await _storage.write(
      key: AppConstants.encryptionKeyName,
      value: base64UrlEncode(key),
    );
    return key;
  }
}
