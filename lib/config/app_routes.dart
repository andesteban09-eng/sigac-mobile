class AppRoutes {
  AppRoutes._();

  // Rutas públicas.
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/registro';
  static const emailVerification = '/verificar-correo';
  static const passwordRecovery = '/recuperar-contrasena';

  // Rutas del paciente.
  static const pacienteHome = '/paciente/inicio';
  static const pacienteAgendar = '/paciente/agendar';
  static const pacienteCitas = '/paciente/citas';
  static const pacientePerfil = '/paciente/perfil';

  // Rutas del profesional.
  static const profesionalHome = '/profesional/inicio';
  static const profesionalAgenda = '/profesional/agenda';
  static const profesionalCitas = '/profesional/citas';
  static const profesionalPerfil = '/profesional/perfil';

  // Rutas compartidas.
  static const unsupportedRole = '/acceso-no-disponible';
  static const passwordChange = '/cambiar-contrasena';
  static const notificaciones = '/notificaciones';
  static const settings = '/configuracion';
}
