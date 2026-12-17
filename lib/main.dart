import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'config/app_access_policy.dart';
import 'config/app_theme.dart';
import 'config/app_router.dart';

import 'controllers/appearance_controller.dart';
import 'controllers/auth_controller.dart';
import 'controllers/onboarding_controller.dart';
import 'controllers/paciente_dashboard_controller.dart';
import 'controllers/profesional_dashboard_controller.dart';
import 'controllers/registration_controller.dart';
import 'controllers/agendamiento_controller.dart';
import 'controllers/agenda_profesional_controller.dart';
import 'controllers/citas_profesional_controller.dart';
import 'controllers/citas_paciente_controller.dart';
import 'controllers/profile_controller.dart';
import 'controllers/notification_controller.dart';

import 'services/notificaciones_api_service.dart';
import 'services/notification_service.dart';
import 'services/profile_service.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';
import 'services/preferences_service.dart';
import 'services/biometric_service.dart';
import 'services/paciente_dashboard_service.dart';
import 'services/agendamiento_service.dart';
import 'services/profesional_dashboard_service.dart';
import 'services/agenda_profesional_service.dart';
import 'services/citas_profesional_service.dart';
import 'services/citas_paciente_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const SigacApp());
}

Future<void> probarNotificaciones() async {
  try {
    final service = NotificationService();

    final settings = await service.requestPermission();

    debugPrint(
      'Permiso de notificaciones: '
      '${settings.authorizationStatus}',
    );

    final token = await service.getToken();

    debugPrint('FCM TOKEN: $token');
  } catch (error) {
    debugPrint('Error inicializando FCM: $error');
  }
}

class SigacApp extends StatefulWidget {
  const SigacApp({super.key});

  @override
  State<SigacApp> createState() => _SigacAppState();
}

class _SigacAppState extends State<SigacApp> with WidgetsBindingObserver {
  late final ApiService _apiService;
  late final PreferencesService _preferencesService;
  late final AppearanceController _appearanceController;

  late final AuthController _authController;
  late final OnboardingController _onboardingController;
  late final PacienteDashboardController _pacienteDashboardController;
  late final ProfesionalDashboardController _profesionalDashboardController;
  late final AgendamientoController _agendamientoController;
  late final ProfileController _profileController;
  late final AgendaProfesionalController _agendaProfesionalController;
  late final CitasProfesionalController _citasProfesionalController;
  late final CitasPacienteController _citasPacienteController;
  late final RegistrationController _registrationController;
  late final NotificationController _notificationController;
  late final GoRouter _router;

  bool _sessionRestorationStarted = false;

  String? _pacienteSessionToken;
  String? _profesionalSessionToken;
  String? _profileSessionToken;
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _apiService = ApiService();

    _preferencesService = PreferencesService();

    _appearanceController = AppearanceController(
      preferencesService: _preferencesService,
    );

    unawaited(_appearanceController.initialize());

    final authService = AuthService(_apiService);

    _authController = AuthController(
      authService: authService,
      storageService: StorageService(),
      preferencesService: _preferencesService,
      biometricService: BiometricService(),
    );

    _notificationController = NotificationController(
      firebase: NotificationService(),
      api: NotificacionesApiService(_apiService),
      onUnauthorized: (token) async {
        await _authController.invalidarSesion(token: token);
      },
    );

    _notificationController.initialize();

    _registrationController = RegistrationController(authService);

    _profileController = ProfileController(ProfileService(_apiService));

    _onboardingController = OnboardingController(
      preferencesService: _preferencesService,
    );

    _pacienteDashboardController = PacienteDashboardController(
      PacienteDashboardService(_apiService),
    );
    _profesionalDashboardController = ProfesionalDashboardController(
      ProfesionalDashboardService(_apiService),
    );
    _agendamientoController = AgendamientoController(
      AgendamientoService(_apiService),
    );
    _agendaProfesionalController = AgendaProfesionalController(
      AgendaProfesionalService(_apiService),
    );

    _citasProfesionalController = CitasProfesionalController(
      CitasProfesionalService(_apiService),
    );

    _citasPacienteController = CitasPacienteController(
      CitasPacienteService(_apiService),
    );

    _authController.addListener(_onAuthChanged);

    _router = AppRouter.create(
      authService: authService,
      appearanceController: _appearanceController,

      authController: _authController,
      registrationController: _registrationController,

      onboardingController: _onboardingController,

      pacienteDashboardController: _pacienteDashboardController,

      profesionalDashboardController: _profesionalDashboardController,

      agendamientoController: _agendamientoController,

      profileController: _profileController,

      notificationController: _notificationController,

      onProfileChanged: _actualizarPerfil,

      agendaProfesionalController: _agendaProfesionalController,

      citasProfesionalController: _citasProfesionalController,

      citasPacienteController: _citasPacienteController,

      onPatientAppointmentsChanged: _actualizarModulosPaciente,

      onProfessionalAppointmentsChanged: _actualizarModulosProfesional,
    );

    _onboardingController.addListener(_onOnboardingChanged);

    unawaited(_onboardingController.initialize());
  }

  void _onAuthChanged() {
    final rol = _authController.user?.rol;

    final accessToken = _authController.accessToken;

    if (accessToken != null) {
      _registrationController.reset();
    }

    final pacienteToken = rol == 'paciente' ? accessToken : null;

    final profesionalToken = rol == 'profesional' ? accessToken : null;

    final profileToken = pacienteToken ?? profesionalToken;
    _notificationController.cambiarSesion(
      AppAccessPolicy.canAccessMobile(rol) ? accessToken : null,
    );

    if (profileToken != _profileSessionToken) {
      _profileSessionToken = profileToken;

      _profileController.limpiar();
    }

    if (pacienteToken != _pacienteSessionToken) {
      _pacienteSessionToken = pacienteToken;

      _pacienteDashboardController.limpiar();

      _agendamientoController.limpiar();

      _citasPacienteController.limpiar();
    }

    if (profesionalToken != _profesionalSessionToken) {
      _profesionalSessionToken = profesionalToken;

      _profesionalDashboardController.limpiar();

      _agendaProfesionalController.limpiar();

      _citasProfesionalController.limpiar();
    }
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

  Future<void> _actualizarPerfil() async {
    final token = _authController.accessToken;
    final rol = _authController.user?.rol;

    if (!mounted || token == null) {
      return;
    }

    if (rol == 'paciente') {
      _pacienteDashboardController.limpiar();

      await _pacienteDashboardController.cargar(token: token);
    } else if (rol == 'profesional') {
      _profesionalDashboardController.limpiar();

      await _profesionalDashboardController.cargar(token: token);
    } else {
      return;
    }

    if (!mounted || _authController.accessToken != token) {
      return;
    }

    final statusCode = rol == 'paciente'
        ? _pacienteDashboardController.statusCode
        : _profesionalDashboardController.statusCode;

    if (statusCode == 401) {
      await _authController.invalidarSesion(token: token);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _onboardingController.removeListener(_onOnboardingChanged);

    _appearanceController.dispose();

    _authController.removeListener(_onAuthChanged);

    _registrationController.dispose();

    _profileController.dispose();

    _router.dispose();

    _agendamientoController.dispose();

    _pacienteDashboardController.dispose();

    _profesionalDashboardController.dispose();

    _agendaProfesionalController.dispose();

    _citasProfesionalController.dispose();

    _citasPacienteController.dispose();

    _onboardingController.dispose();

    _authController.dispose();

    _notificationController.dispose();

    _apiService.close();

    super.dispose();
  }

  Future<void> _actualizarModulosPaciente() async {
    final token = _authController.accessToken;

    if (!mounted || token == null || _authController.user?.rol != 'paciente') {
      return;
    }

    await Future.wait<void>([
      _pacienteDashboardController.cargar(token: token),

      _citasPacienteController.actualizar(token: token),
    ]);

    if (!mounted || _authController.accessToken != token) {
      return;
    }

    if (_pacienteDashboardController.statusCode == 401 ||
        _citasPacienteController.statusCode == 401) {
      await _authController.invalidarSesion(token: token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appearanceController,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'SIGAC',
          debugShowCheckedModeBanner: false,

          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appearanceController.themeMode,

          routerConfig: _router,

          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);

            final textScaler =
                _appearanceController.fontSize == AppFontSize.system
                ? mediaQuery.textScaler
                : mediaQuery.textScaler.clamp(
                    minScaleFactor: _appearanceController.fontScale,
                  );

            return MediaQuery(
              data: mediaQuery.copyWith(textScaler: textScaler),
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }

  Future<void> _actualizarModulosProfesional() async {
    final token = _authController.accessToken;

    if (!mounted ||
        token == null ||
        _authController.user?.rol != 'profesional') {
      return;
    }

    await Future.wait<void>([
      _profesionalDashboardController.cargar(token: token),

      _agendaProfesionalController.actualizar(token: token),

      _citasProfesionalController.actualizar(token: token),
    ]);

    if (!mounted || _authController.accessToken != token) {
      return;
    }

    if (_profesionalDashboardController.statusCode == 401 ||
        _agendaProfesionalController.statusCode == 401 ||
        _citasProfesionalController.statusCode == 401) {
      await _authController.invalidarSesion(token: token);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    final token = _authController.accessToken;

    if (token == null ||
        !AppAccessPolicy.canAccessMobile(_authController.user?.rol)) {
      return;
    }

    unawaited(_notificationController.sincronizarDispositivo(forzar: true));

    unawaited(_notificationController.sincronizarNotificaciones());
  }
}
