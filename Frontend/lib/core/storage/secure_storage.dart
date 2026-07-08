import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const _tokenKey = 'jwt_token';
  static const _emailKey = 'user_email';
  static const _roleKey = 'user_role';
  static const _apiKeyKey = 'openrouter_api_key';
  static const _modelKey = 'selected_model';

  // Token
  static Future<void> saveToken(String token) => _storage.write(key: _tokenKey, value: token);
  static Future<String?> getToken() => _storage.read(key: _tokenKey);
  static Future<void> deleteToken() => _storage.delete(key: _tokenKey);

  // Email
  static Future<void> saveEmail(String email) => _storage.write(key: _emailKey, value: email);
  static Future<String?> getEmail() => _storage.read(key: _emailKey);

  // Role
  static Future<void> saveRole(String role) => _storage.write(key: _roleKey, value: role);
  static Future<String?> getRole() => _storage.read(key: _roleKey);

  // API Key
  static Future<void> saveApiKey(String apiKey) => _storage.write(key: _apiKeyKey, value: apiKey);
  static Future<String?> getApiKey() => _storage.read(key: _apiKeyKey);

  // Model
  static Future<void> saveModel(String model) => _storage.write(key: _modelKey, value: model);
  static Future<String?> getModel() => _storage.read(key: _modelKey);

  // Clear all
  static Future<void> clearAll() => _storage.deleteAll();
}
