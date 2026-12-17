class Cita {
  final int id;
  final int idHorario;
  final DateTime fechaCita;
  final String estado;

  final String? detalle;
  final int numReprogramaciones;
  final int reprogramacionesRestantes;

  final bool puedeReprogramar;
  final bool puedeCancelar;
  final bool puedeEditarDetalle;

  final ServicioCita? servicio;
  final TipoServicioCita? tipoServicio;
  final ProfesionalCita? profesional;
  final SedeCita? sede;
  final String? consultorio;

  const Cita({
    required this.id,
    required this.idHorario,
    required this.fechaCita,
    required this.estado,
    required this.numReprogramaciones,
    required this.reprogramacionesRestantes,
    required this.puedeReprogramar,
    required this.puedeCancelar,
    required this.puedeEditarDetalle,
    this.detalle,
    this.servicio,
    this.tipoServicio,
    this.profesional,
    this.sede,
    this.consultorio,
  });

  factory Cita.fromJson(Map<String, dynamic> json) {
    return Cita(
      id: int.parse(json['idcita'].toString()),

      idHorario: int.parse(json['idhorariodispo'].toString()),

      fechaCita: DateTime.parse(json['fechacita'] as String),

      estado: json['estadocita'] as String,

      detalle: json['detalle']?.toString(),

      numReprogramaciones: int.parse(json['numreprogramaciones'].toString()),

      reprogramacionesRestantes: int.parse(
        json['reprogramaciones_restantes'].toString(),
      ),

      puedeReprogramar: json['puede_reprogramar'] as bool,

      puedeCancelar: json['puede_cancelar'] as bool,

      puedeEditarDetalle: json['puede_editar_detalle'] as bool,

      servicio: json['servicio'] == null
          ? null
          : ServicioCita.fromJson(json['servicio'] as Map<String, dynamic>),

      tipoServicio: json['tipo_servicio'] == null
          ? null
          : TipoServicioCita.fromJson(
              json['tipo_servicio'] as Map<String, dynamic>,
            ),

      profesional: json['profesional'] == null
          ? null
          : ProfesionalCita.fromJson(
              json['profesional'] as Map<String, dynamic>,
            ),

      sede: json['sede'] == null
          ? null
          : SedeCita.fromJson(json['sede'] as Map<String, dynamic>),

      consultorio: json['consultorio']?.toString(),
    );
  }

  bool get puedeGestionar =>
      puedeCancelar || puedeReprogramar || puedeEditarDetalle;
}

class ServicioCita {
  final int id;
  final String nombre;

  const ServicioCita({required this.id, required this.nombre});

  factory ServicioCita.fromJson(Map<String, dynamic> json) {
    return ServicioCita(
      id: int.parse(json['idservicio'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}

class TipoServicioCita {
  final int id;
  final String nombre;

  const TipoServicioCita({required this.id, required this.nombre});

  factory TipoServicioCita.fromJson(Map<String, dynamic> json) {
    return TipoServicioCita(
      id: int.parse(json['idtiposervicio'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}

class ProfesionalCita {
  final int id;
  final String nombre;

  const ProfesionalCita({required this.id, required this.nombre});

  factory ProfesionalCita.fromJson(Map<String, dynamic> json) {
    return ProfesionalCita(
      id: int.parse(json['idprofesionalsalud'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}

class SedeCita {
  final int id;
  final String nombre;

  const SedeCita({required this.id, required this.nombre});

  factory SedeCita.fromJson(Map<String, dynamic> json) {
    return SedeCita(
      id: int.parse(json['idsede'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}
