import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Gestiona el almacenamiento seguro del JWT y datos basicos de sesion.
class TokenStorageService {
  static const String _tokenKey = 'jwt_token';
  static const String _emailKey = 'user_email';
  static const String _nombreKey = 'user_nombre';
  static const String _baseUrlKey = 'api_base_url';

  final FlutterSecureStorage _storage;

  TokenStorageService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveSession({
    required String token,
    required String email,
    required String nombre,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _emailKey, value: email);
    await _storage.write(key: _nombreKey, value: nombre);
  }

  Future<String?> getToken() => _storage.read(key: _tokenKey);

  Future<String?> getEmail() => _storage.read(key: _emailKey);

  Future<String?> getNombre() => _storage.read(key: _nombreKey);

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _emailKey);
    await _storage.delete(key: _nombreKey);
  }

  Future<void> saveBaseUrl(String url) =>
      _storage.write(key: _baseUrlKey, value: url);

  Future<String?> getBaseUrl() => _storage.read(key: _baseUrlKey);
}
