import 'cita.dart';

class CitaProfesional {
  final int id;
  final DateTime fechaCita;
  final String estado;
  final PacienteCita? paciente;
  final ServicioCita? servicio;
  final SedeCita? sede;
  final String? consultorio;
  final bool puedeRealizar;

  const CitaProfesional({
    required this.id,
    required this.fechaCita,
    required this.estado,
    required this.puedeRealizar,
    this.paciente,
    this.servicio,
    this.sede,
    this.consultorio,
  });

  factory CitaProfesional.fromJson(Map<String, dynamic> json) {
    return CitaProfesional(
      id: int.parse(json['idcita'].toString()),

      fechaCita: DateTime.parse(json['fechacita'] as String),

      estado: json['estadocita'] as String,

      paciente: json['paciente'] == null
          ? null
          : PacienteCita.fromJson(json['paciente'] as Map<String, dynamic>),

      servicio: json['servicio'] == null
          ? null
          : ServicioCita.fromJson(json['servicio'] as Map<String, dynamic>),

      sede: json['sede'] == null
          ? null
          : SedeCita.fromJson(json['sede'] as Map<String, dynamic>),

      consultorio: json['consultorio']?.toString(),

      puedeRealizar: json['puede_realizar'] as bool,
    );
  }
}

class PacienteCita {
  final int id;
  final String nombre;

  const PacienteCita({required this.id, required this.nombre});

  factory PacienteCita.fromJson(Map<String, dynamic> json) {
    return PacienteCita(
      id: int.parse(json['idpaciente'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}
