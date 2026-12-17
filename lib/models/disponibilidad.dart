import 'horario_disponible.dart';

class Disponibilidad {
  final int idServicio;
  final String desde;
  final String hasta;
  final String zonaHoraria;
  final List<String> fechasDisponibles;
  final List<HorarioDisponible> horarios;

  const Disponibilidad({
    required this.idServicio,
    required this.desde,
    required this.hasta,
    required this.zonaHoraria,
    required this.fechasDisponibles,
    required this.horarios,
  });

  factory Disponibilidad.fromJson(Map<String, dynamic> json) {
    return Disponibilidad(
      idServicio: int.parse(json['idservicio'].toString()),
      desde: json['desde'] as String,
      hasta: json['hasta'] as String,
      zonaHoraria: json['zona_horaria'] as String,
      fechasDisponibles: List<String>.unmodifiable(
        json['fechas_disponibles'] as List,
      ),
      horarios: List<HorarioDisponible>.unmodifiable(
        (json['horarios'] as List).map(
          (item) => HorarioDisponible.fromJson(item as Map<String, dynamic>),
        ),
      ),
    );
  }

  bool tieneDisponibilidad(String fecha) {
    return fechasDisponibles.contains(fecha);
  }

  List<HorarioDisponible> horariosPorFecha(String fecha) {
    return horarios
        .where((horario) => horario.fecha == fecha)
        .toList(growable: false);
  }
}
