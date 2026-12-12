import 'cita.dart';

class PacienteDashboard {
  final bool perfilCompleto;
  final int citasPendientes;
  final Cita? proximaCita;

  const PacienteDashboard({
    required this.perfilCompleto,
    required this.citasPendientes,
    this.proximaCita,
  });

  factory PacienteDashboard.fromJson(Map<String, dynamic> json) {
    final metricas = json['metricas'] as Map<String, dynamic>;

    return PacienteDashboard(
      perfilCompleto: json['perfil_completo'] as bool,
      citasPendientes: int.parse(metricas['pendientes'].toString()),
      proximaCita: json['proxima_cita'] == null
          ? null
          : Cita.fromJson(json['proxima_cita'] as Map<String, dynamic>),
    );
  }
}
