import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt', value: token);
  }

  static Future<String?> get token async {
    return await _storage.read(key: 'jwt');
  }

  static Future<void> clear() async {
    await _storage.delete(key: 'jwt');
  }
}
