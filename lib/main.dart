import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'config/app_theme.dart';
import 'config/app_router.dart';

import 'controllers/auth_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'controllers/paciente_dashboard_controller.dart';

import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'services/preferences_service.dart';
import 'services/biometric_service.dart';
import 'services/paciente_dashboard_service.dart';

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
  late final PacienteDashboardController _pacienteDashboardController;

  late final GoRouter _router;

  bool _sessionRestorationStarted = false;

  String? _pacienteSessionToken;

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

    _pacienteDashboardController = PacienteDashboardController(
      PacienteDashboardService(_apiService),
    );

    _authController.addListener(_onAuthChanged);

    _router = AppRouter.create(
      authController: _authController,
      onboardingController: _onboardingController,
      pacienteDashboardController: _pacienteDashboardController,
    );

    _onboardingController.addListener(_onOnboardingChanged);

    unawaited(_onboardingController.initialize());
  }

  void _onAuthChanged() {
    final token = _authController.user?.rol == 'paciente'
        ? _authController.accessToken
        : null;

    if (token == _pacienteSessionToken) {
      return;
    }

    _pacienteSessionToken = token;

    _pacienteDashboardController.limpiar();
  }

  void _onOnboardingChanged() {
    if (!mounted ||
        _onboardingController.isInitializing ||
        !_onboardingController.isCompleted ||
        _sessionRestorationStarted) {
      return;
    }

    _sessionRestorationStarted = true;

    unawaited(_authController.restoreSession());
  }

  @override
  void dispose() {
    _onboardingController.removeListener(_onOnboardingChanged);

    _authController.removeListener(_onAuthChanged);

    _router.dispose();

    _pacienteDashboardController.dispose();

    _onboardingController.dispose();

    _authController.dispose();

    _apiService.close();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SIGAC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
