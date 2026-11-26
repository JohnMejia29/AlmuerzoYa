import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/almuerzo.dart';
import 'api_exceptions.dart';
import 'token_storage_service.dart';

/// Servicio CRUD de pedidos de almuerzo que adjunta el Bearer JWT y maneja 401.
class AlmuerzoService {
  final TokenStorageService _tokenStorage;
  final http.Client _client;

  AlmuerzoService({
    required TokenStorageService tokenStorage,
    http.Client? client,
  })  : _tokenStorage = tokenStorage,
        _client = client ?? http.Client();

  Future<List<Almuerzo>> listarPedidos() async {
    final response = await _send(
      method: 'GET',
      path: '/almuerzos',
    );
    final list = jsonDecode(response.body) as List<dynamic>;
    return list
        .map((item) => Almuerzo.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Almuerzo> obtenerPedido(int id) async {
    final response = await _send(
      method: 'GET',
      path: '/almuerzos/$id',
    );
    return Almuerzo.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Almuerzo> crearPedido(Almuerzo almuerzo) async {
    final response = await _send(
      method: 'POST',
      path: '/almuerzos',
      body: almuerzo.toRequestJson(),
    );
    return Almuerzo.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<Almuerzo> actualizarPedido(int id, Almuerzo almuerzo) async {
    final response = await _send(
      method: 'PUT',
      path: '/almuerzos/$id',
      body: almuerzo.toRequestJson(),
    );
    return Almuerzo.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> eliminarPedido(int id) async {
    await _send(
      method: 'DELETE',
      path: '/almuerzos/$id',
    );
  }

  Future<http.Response> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.trim().isEmpty) {
      await _tokenStorage.clearSession();
      throw const UnauthorizedException();
    }

    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };

    try {
      late http.Response response;
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15));
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(const Duration(seconds: 15));
          break;
        case 'DELETE':
          response = await _client
              .delete(uri, headers: headers)
              .timeout(const Duration(seconds: 15));
          break;
        default:
          throw ApiException('Metodo HTTP no soportado: $method');
      }

      if (response.statusCode == 401) {
        await _tokenStorage.clearSession();
        throw const UnauthorizedException();
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response;
      }

      throw ApiException(
        _extractErrorMessage(response),
        statusCode: response.statusCode,
      );
    } on SocketException {
      throw const ApiException(
        'Sin conexion con la API. Verifica tu red o la URL configurada.',
      );
    } on TimeoutException {
      throw const ApiException(
        'La peticion tardo demasiado en responder.',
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
      // Ignora si el cuerpo no es JSON.
    }
    return 'Error del servidor (${response.statusCode}).';
  }
}
