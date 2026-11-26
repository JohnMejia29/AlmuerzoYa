# AlmuerzoYa App - Cliente Móvil Flutter

Aplicación móvil en Flutter (Dart 3 y Material 3) para la gestión de pedidos de almuerzo (**AlmuerzoYa**), conectada a `almuerzoservice` mediante tokens JWT y almacenamiento seguro (`flutter_secure_storage`).

## Estructura del proyecto

- `lib/config/`: `ApiConfig` (URL base para emulador, red local y Render).
- `lib/models/`: `Almuerzo`, `AuthResponse`.
- `lib/services/`: `AuthService`, `AlmuerzoService`, `TokenStorageService`, `ApiException`, `UnauthorizedException`.
- `lib/screens/`: `LoginScreen`, `RegisterScreen`, `AlmuerzosScreen`, `AlmuerzoFormScreen`.
- `lib/widgets/`: `AlmuerzoCard`, `ApiUrlDialog`.

## Funcionalidades

- Registro e inicio de sesión con validaciones y mensajes claros.
- Sesión persistente mediante `flutter_secure_storage`.
- Listado, registro, edición, marcado como entregado y anulación (con confirmación) de pedidos.
- Visualización de cantidad, precio unitario y total en soles (`S/`).
- Manejo automático de HTTP `401` (elimina el token y redirige al login).
- **Complementarias**:
  - Filtros **Todos / Pendientes / Entregados**.
  - **Buscador** por nombre del cliente o plato.

## Configuración de URL de la API

Puedes cambiar la URL de dos formas:

1. **Desde la app** (pantalla de login, ícono de engranaje arriba a la derecha):
   - **Emulador Android**: `http://10.0.2.2:8080`
   - **Celular físico (misma red Wi-Fi)**: `http://<IP-LOCAL-DE-TU-PC>:8080`
   - **Producción (Render)**: `https://<tu-servicio>.onrender.com`
2. **Al compilar** mediante `--dart-define`:
   ```powershell
   flutter run --dart-define=API_BASE_URL=https://tu-servicio.onrender.com
   ```

> **Seguridad HTTP/HTTPS en Android**: `AndroidManifest.xml` utiliza `network_security_config.xml` para exigir HTTPS en producción y permitir HTTP solo en `10.0.2.2`, `localhost` y `127.0.0.1` (y en compilaciones `debug` para probar en red local).

## Ejecución y pruebas

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```

## Generar APK de Android

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://tu-servicio.onrender.com
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`.
