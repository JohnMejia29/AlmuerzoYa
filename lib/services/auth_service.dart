import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/auth_response.dart';
import 'api_exceptions.dart';
import 'token_storage_service.dart';

/// Servicio de autenticacion contra /auth/login y /auth/register.
class AuthService {
  final TokenStorageService _tokenStorage;
  final http.Client _client;

  AuthService({
    required TokenStorageService tokenStorage,
    http.Client? client,
  })  : _tokenStorage = tokenStorage,
        _client = client ?? http.Client();

  Future<bool> hasActiveSession() async {
    final token = await _tokenStorage.getToken();
    return token != null && token.trim().isNotEmpty;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return _authenticate(
      path: '/auth/login',
      body: {
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<AuthResponse> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    return _authenticate(
      path: '/auth/register',
      body: {
        'nombre': nombre.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<void> logout() => _tokenStorage.clearSession();

  Future<AuthResponse> _authenticate({
    required String path,
    required Map<String, dynamic> body,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    try {
      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final auth = AuthResponse.fromJson(data);
        await _tokenStorage.saveSession(
          token: auth.token,
          email: auth.email,
          nombre: auth.nombre,
        );
        return auth;
      }

      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    } on SocketException {
      throw const ApiException(
        'No se pudo conectar con el servidor. Verifica la URL de la API y tu red.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Tiempo de espera agotado al conectar con el servidor.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Error de comunicacion HTTP con el servidor.',
      );
    }
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final details = json['details'];
      if (details is Map && details.isNotEmpty) {
        return details.values.join('\n');
      }
      if (json['message'] is String && (json['message'] as String).isNotEmpty) {
        return json['message'] as String;
      }
    } catch (_) {
      // Ignora errores de parseo si el cuerpo no es JSON.
    }
    if (response.statusCode == 401) {
      return 'Correo o contrasena incorrectos.';
    }
    return 'Error del servidor (${response.statusCode}).';
  }
}
