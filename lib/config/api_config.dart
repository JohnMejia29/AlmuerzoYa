/// Configuracion de URL base de la API para emulador, celular fisico y Render.
class ApiConfig {
  static const String emulatorUrl = 'http://10.0.2.2:8080';
  static const String localNetworkExampleUrl = 'http://192.168.1.100:8080';
  static const String renderExampleUrl = 'https://almuerzoservice-e8m2.onrender.com';

  /// Permite sobreescribir en compilacion con:
  /// flutter run --dart-define=API_BASE_URL=https://almuerzoservice-e8m2.onrender.com
  static const String _envBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: renderExampleUrl,
  );

  static String _activeBaseUrl = _envBaseUrl;

  static String get baseUrl => _activeBaseUrl;

  static void setBaseUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    _activeBaseUrl =
        trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }
}
