/// Modelo de respuesta para /auth/login y /auth/register.
class AuthResponse {
  final String token;
  final String email;
  final String nombre;
  final String rol;

  const AuthResponse({
    required this.token,
    required this.email,
    required this.nombre,
    required this.rol,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      email: json['email'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      rol: json['rol'] as String? ?? 'USER',
    );
  }
}
