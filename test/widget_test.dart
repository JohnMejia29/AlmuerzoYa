import 'package:almuerzoya_app/config/api_config.dart';
import 'package:almuerzoya_app/config/app_theme.dart';
import 'package:almuerzoya_app/models/almuerzo.dart';
import 'package:almuerzoya_app/screens/almuerzo_detail_screen.dart';
import 'package:almuerzoya_app/screens/almuerzo_form_screen.dart';
import 'package:almuerzoya_app/screens/login_screen.dart';
import 'package:almuerzoya_app/screens/register_screen.dart';
import 'package:almuerzoya_app/services/almuerzo_service.dart';
import 'package:almuerzoya_app/services/auth_service.dart';
import 'package:almuerzoya_app/services/token_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Almuerzo.fromJson calcula y lee campos correctamente', () {
    final almuerzo = Almuerzo.fromJson({
      'id': 5,
      'cliente': 'Pedro Castillo',
      'plato': 'Arroz con pato',
      'cantidad': 3,
      'precio': 18.5,
      'total': 55.5,
      'fechaPedido': '2026-11-26',
      'entregado': false,
    });

    expect(almuerzo.id, 5);
    expect(almuerzo.cliente, 'Pedro Castillo');
    expect(almuerzo.total, 55.5);
    expect(almuerzo.entregado, false);
    expect(almuerzo.toRequestJson().containsKey('usuarioId'), false);
  });

  test('ApiConfig normaliza barra final de la URL', () {
    ApiConfig.setBaseUrl('https://almuerzoservice.onrender.com/');
    expect(ApiConfig.baseUrl, 'https://almuerzoservice.onrender.com');
    ApiConfig.setBaseUrl(ApiConfig.emulatorUrl);
  });

  for (final width in [360.0, 390.0, 430.0]) {
    testWidgets('LoginScreen sin desbordamientos en ancho $width px y teclado',
        (WidgetTester tester) async {
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final storage = TokenStorageService();
      final authService = AuthService(tokenStorage: storage);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: LoginScreen(
            tokenStorage: storage,
            authService: authService,
          ),
        ),
      );

      expect(find.text('AlmuerzoYa'), findsOneWidget);
      expect(find.text('Iniciar sesion'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);

      // Simula teclado abierto
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Iniciar sesion'));
      await tester.pump();
      expect(find.text('Ingresa tu correo electronico'), findsOneWidget);
      expect(find.text('Ingresa tu contrasena'), findsOneWidget);
    });
  }

  testWidgets('RegisterScreen valida los 3 campos del PDF sin campos extra',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = TokenStorageService();
    final authService = AuthService(tokenStorage: storage);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: RegisterScreen(
          tokenStorage: storage,
          authService: authService,
        ),
      ),
    );

    expect(find.text('Nombre'), findsOneWidget);
    expect(find.text('Correo electronico'), findsOneWidget);
    expect(find.text('Contrasena'), findsOneWidget);
    expect(find.text('Ya tengo una cuenta'), findsOneWidget);

    await tester.tap(find.text('Crear cuenta').last);
    await tester.pump();

    expect(find.text('El nombre es obligatorio'), findsOneWidget);
    expect(find.text('El correo es obligatorio'), findsOneWidget);
    expect(find.text('Minimo 6 caracteres'), findsOneWidget);
  });

  testWidgets('AlmuerzoDetailScreen muestra datos reales y acciones',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = TokenStorageService();
    final almuerzoService = AlmuerzoService(tokenStorage: storage);
    const pedido = Almuerzo(
      id: 12,
      cliente: 'Maria Lopez',
      plato: 'Seco de cabrito',
      cantidad: 2,
      precio: 22.50,
      total: 45.00,
      fechaPedido: '2026-11-26',
      entregado: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AlmuerzoDetailScreen(
          almuerzoService: almuerzoService,
          pedido: pedido,
          onUnauthorized: () {},
        ),
      ),
    );

    expect(find.text('Detalle del pedido'), findsOneWidget);
    expect(find.text('#12'), findsOneWidget);
    expect(find.text('Maria Lopez'), findsOneWidget);
    expect(find.text('Seco de cabrito'), findsOneWidget);
    expect(find.text('S/ 45.00'), findsOneWidget);
    expect(find.text('Marcar como entregado'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Anular'), findsOneWidget);
  });

  testWidgets('AlmuerzoFormScreen calcula total automaticamente',
      (WidgetTester tester) async {
    final storage = TokenStorageService();
    final almuerzoService = AlmuerzoService(tokenStorage: storage);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: AlmuerzoFormScreen(
          almuerzoService: almuerzoService,
          onUnauthorized: () {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(2), '3');
    await tester.enterText(find.byType(TextFormField).at(3), '15.00');
    await tester.pump();

    expect(find.text('S/ 45.00'), findsOneWidget);
    expect(find.text('Guardar pedido'), findsOneWidget);
  });
}
