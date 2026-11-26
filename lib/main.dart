import 'package:flutter/material.dart';

import 'config/api_config.dart';
import 'config/app_theme.dart';
import 'screens/almuerzos_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/token_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlmuerzoYaApp());
}

class AlmuerzoYaApp extends StatelessWidget {
  const AlmuerzoYaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlmuerzoYa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatefulWidget {
  const _SessionGate();

  @override
  State<_SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<_SessionGate> {
  final TokenStorageService _tokenStorage = TokenStorageService();
  late final AuthService _authService;
  late final Future<bool> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(tokenStorage: _tokenStorage);
    _sessionFuture = _bootstrap();
  }

  Future<bool> _bootstrap() async {
    final savedUrl = await _tokenStorage.getBaseUrl();
    if (savedUrl != null && savedUrl.trim().isNotEmpty) {
      ApiConfig.setBaseUrl(savedUrl);
    }
    return _authService.hasActiveSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppTheme.petrolDark,
            body: Center(
              child: CircularProgressIndicator(color: AppTheme.mint),
            ),
          );
        }

        final hasSession = snapshot.data ?? false;
        if (hasSession) {
          return AlmuerzosScreen(
            tokenStorage: _tokenStorage,
            authService: _authService,
          );
        }

        return LoginScreen(
          tokenStorage: _tokenStorage,
          authService: _authService,
        );
      },
    );
  }
}
