import 'cita_profesional.dart';

class ProfesionalDashboard {
  final bool perfilActivo;
  final bool puedeAtender;
  final String? estadoOperativo;

  final ProfesionalMetricas metricas;

  final CitaProfesional? proximaCita;

  final List<CitaProfesional> citasPorAtender;

  const ProfesionalDashboard({
    required this.perfilActivo,
    required this.puedeAtender,
    required this.estadoOperativo,
    required this.metricas,
    required this.proximaCita,
    required this.citasPorAtender,
  });

  factory ProfesionalDashboard.fromJson(Map<String, dynamic> json) {
    return ProfesionalDashboard(
      perfilActivo: json['perfil_activo'] as bool,

      puedeAtender: json['puede_atender'] as bool,

      estadoOperativo: json['estado_operativo']?.toString(),

      metricas: ProfesionalMetricas.fromJson(
        json['metricas'] as Map<String, dynamic>,
      ),

      proximaCita: json['proxima_cita'] == null
          ? null
          : CitaProfesional.fromJson(
              json['proxima_cita'] as Map<String, dynamic>,
            ),

      citasPorAtender: List.unmodifiable(
        (json['citas_por_atender'] as List).map(
          (item) => CitaProfesional.fromJson(item as Map<String, dynamic>),
        ),
      ),
    );
  }
}

class ProfesionalMetricas {
  final int hoy;
  final int pendientes;
  final int confirmadas;
  final int realizadas;
  final int canceladas;
  final int noAsistio;

  const ProfesionalMetricas({
    required this.hoy,
    required this.pendientes,
    required this.confirmadas,
    required this.realizadas,
    required this.canceladas,
    required this.noAsistio,
  });

  factory ProfesionalMetricas.fromJson(Map<String, dynamic> json) {
    return ProfesionalMetricas(
      hoy: json['hoy'] as int,
      pendientes: json['pendientes'] as int,
      confirmadas: json['confirmadas'] as int,
      realizadas: json['realizadas'] as int,
      canceladas: json['canceladas'] as int,
      noAsistio: json['no_asistio'] as int,
    );
  }
}
