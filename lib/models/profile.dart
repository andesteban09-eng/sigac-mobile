import 'user.dart';

class Profile {
  final User user;
  final bool perfilCompleto;
  final bool puedeEditarDocumento;
  final ProfileDetails? details;

  const Profile({
    required this.user,
    required this.perfilCompleto,
    required this.puedeEditarDocumento,
    required this.details,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final user = User.fromJson(json['user'] as Map<String, dynamic>);

    final perfilCompleto = json['perfil_completo'] as bool;

    final puedeEditarDocumento = json['puede_editar_documento'] as bool;

    final rawDetails = json['perfil'];

    final details = rawDetails == null
        ? null
        : ProfileDetails.fromJson(rawDetails as Map<String, dynamic>);

    if (perfilCompleto != (details != null)) {
      throw const FormatException('Estado de perfil inconsistente.');
    }

    return Profile(
      user: user,
      perfilCompleto: perfilCompleto,
      puedeEditarDocumento: puedeEditarDocumento,
      details: details,
    );
  }

  bool get esPaciente => user.rol == 'paciente';

  bool get esProfesional => user.rol == 'profesional';

  bool get puedeEditar => esPaciente || (esProfesional && perfilCompleto);
}

class ProfileDetails {
  final String tipoDocumento;
  final String numeroDocumento;
  final String telefono;
  final String? ciudad;
  final String? direccion;
  final String estado;

  const ProfileDetails({
    required this.tipoDocumento,
    required this.numeroDocumento,
    required this.telefono,
    required this.ciudad,
    required this.direccion,
    required this.estado,
  });

  factory ProfileDetails.fromJson(Map<String, dynamic> json) {
    return ProfileDetails(
      tipoDocumento: json['tipodoc'] as String,
      numeroDocumento: json['numdoc'] as String,
      telefono: json['telefono'] as String,
      ciudad: json['ciudad'] as String?,
      direccion: json['direccion'] as String?,
      estado: json['estado'] as String,
    );
  }
}
