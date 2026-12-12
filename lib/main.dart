import 'package:material_ui/material_ui.dart';

import 'services/preferences_service.dart';
import 'services/biometric_service.dart';
import 'config/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'views/auth/login_view.dart';
import 'views/shared/session_view.dart';
import 'views/shared/splash_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const SigacApp());
}

class SigacApp extends StatefulWidget {
  const SigacApp({super.key});

  @override
  State<SigacApp> createState() => _SigacAppState();
}

class _SigacAppState extends State<SigacApp> {
  late final ApiService _apiService;
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();

    _apiService = ApiService();

    _authController = AuthController(
      authService: AuthService(_apiService),
      storageService: StorageService(),
      preferencesService: PreferencesService(),
      biometricService: BiometricService(),
    );

    _authController.restoreSession();
  }

  @override
  void dispose() {
    _authController.dispose();
    _apiService.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SIGAC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      home: ListenableBuilder(
        listenable: _authController,

        builder: (context, child) {
          if (_authController.isInitializing ||
              _authController.restorationFailed) {
            return SplashView(controller: _authController);
          }

          if (_authController.isAuthenticated) {
            return SessionView(controller: _authController);
          }

          return LoginView(controller: _authController);
        },
      ),
    );
  }
}
