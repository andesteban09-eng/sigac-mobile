import 'package:material_ui/material_ui.dart';
import 'config/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'services/preferences_service.dart';
import 'services/biometric_service.dart';
import 'views/auth/login_view.dart';
import 'views/onboarding/onboarding_view.dart';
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

  late final PreferencesService _preferencesService;

  late final AuthController _authController;

  late final OnboardingController _onboardingController;

  late final Listenable _controllers;

  @override
  void initState() {
    super.initState();

    _apiService = ApiService();

    _preferencesService = PreferencesService();

    _authController = AuthController(
      authService: AuthService(_apiService),
      storageService: StorageService(),
      preferencesService: _preferencesService,
      biometricService: BiometricService(),
    );

    _onboardingController = OnboardingController(
      preferencesService: _preferencesService,
    );

    _controllers = Listenable.merge([_authController, _onboardingController]);

    _initialize();
  }

  Future<void> _initialize() async {
    await _onboardingController.initialize();

    if (!mounted) {
      return;
    }

    if (_onboardingController.isCompleted) {
      await _authController.restoreSession();
    }
  }

  Future<void> _onboardingCompleted() async {
    await _authController.restoreSession();
  }

  @override
  void dispose() {
    _onboardingController.dispose();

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
        listenable: _controllers,

        builder: (context, child) {
          if (_onboardingController.isInitializing) {
            return SplashView(controller: _authController);
          }

          if (!_onboardingController.isCompleted) {
            if (_onboardingController.error != null &&
                _onboardingController.currentPage == 0) {
              // La vista permite volver a intentar
              // guardar la preferencia.
            }

            return OnboardingView(
              controller: _onboardingController,
              onCompleted: _onboardingCompleted,
            );
          }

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
