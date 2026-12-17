class AppAccessPolicy {
  AppAccessPolicy._();

  static const Set<String> supportedRoles = {'paciente', 'profesional'};

  static bool canAccessMobile(String? rol) {
    return supportedRoles.contains(rol?.toLowerCase());
  }

  static String roleLabel(String? rol) {
    return switch (rol?.toLowerCase()) {
      'administrador' => 'Administrador',
      'auxiliar' => 'Auxiliar',
      'profesional' => 'Profesional de la salud',
      'paciente' => 'Paciente',
      _ => 'No reconocido',
    };
  }

  static String restrictedAccessMessage(String? rol) {
    return switch (rol?.toLowerCase()) {
      'administrador' =>
        'El rol de administrador solamente puede ingresar '
            'a SIGAC desde la página web.',
      'auxiliar' =>
        'El rol de auxiliar solamente puede ingresar '
            'a SIGAC desde la página web.',
      _ => 'Tu rol no tiene acceso a SIGAC Móvil.',
    };
  }
}
