/// Excepcion lanzada cuando la API responde 401 (token ausente, invalido o vencido).
class UnauthorizedException implements Exception {
  final String message;

  const UnauthorizedException([
    this.message = 'Tu sesion ha expirado. Inicia sesion nuevamente.',
  ]);

  @override
  String toString() => message;
}

/// Excepcion general de negocio o red al consumir la API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
