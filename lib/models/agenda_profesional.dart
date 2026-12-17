import 'cita_profesional.dart';

class AgendaProfesional {
  final String desde;
  final String hasta;
  final String zonaHoraria;
  final bool perfilActivo;
  final bool puedeAtender;
  final String? estadoOperativo;
  final List<CitaProfesional> citas;

  const AgendaProfesional({
    required this.desde,
    required this.hasta,
    required this.zonaHoraria,
    required this.perfilActivo,
    required this.puedeAtender,
    required this.estadoOperativo,
    required this.citas,
  });

  factory AgendaProfesional.fromJson(Map<String, dynamic> json) {
    return AgendaProfesional(
      desde: json['desde'] as String,
      hasta: json['hasta'] as String,
      zonaHoraria: json['zona_horaria'] as String,
      perfilActivo: json['perfil_activo'] as bool,
      puedeAtender: json['puede_atender'] as bool,
      estadoOperativo: json['estado_operativo'] as String?,
      citas: List<CitaProfesional>.unmodifiable(
        (json['citas'] as List<dynamic>).map(
          (cita) => CitaProfesional.fromJson(cita as Map<String, dynamic>),
        ),
      ),
    );
  }
}
