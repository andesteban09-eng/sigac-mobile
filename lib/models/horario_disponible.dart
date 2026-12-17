class HorarioDisponible {
  final int id;
  final String fecha;
  final DateTime fechaHora;
  final ProfesionalDisponible profesional;
  final SedeDisponible sede;
  final String? consultorio;

  const HorarioDisponible({
    required this.id,
    required this.fecha,
    required this.fechaHora,
    required this.profesional,
    required this.sede,
    this.consultorio,
  });

  factory HorarioDisponible.fromJson(Map<String, dynamic> json) {
    return HorarioDisponible(
      id: int.parse(json['idhorariodispo'].toString()),
      fecha: json['fecha'] as String,
      fechaHora: DateTime.parse(json['fechahora'] as String),
      profesional: ProfesionalDisponible.fromJson(
        json['profesional'] as Map<String, dynamic>,
      ),
      sede: SedeDisponible.fromJson(json['sede'] as Map<String, dynamic>),
      consultorio: json['consultorio']?.toString(),
    );
  }
}

class ProfesionalDisponible {
  final int id;
  final String nombre;

  const ProfesionalDisponible({required this.id, required this.nombre});

  factory ProfesionalDisponible.fromJson(Map<String, dynamic> json) {
    return ProfesionalDisponible(
      id: int.parse(json['idprofesionalsalud'].toString()),
      nombre: json['nombre'] as String,
    );
  }
}

class SedeDisponible {
  final int id;
  final String nombre;
  final String? ciudad;
  final String? direccion;

  const SedeDisponible({
    required this.id,
    required this.nombre,
    this.ciudad,
    this.direccion,
  });

  factory SedeDisponible.fromJson(Map<String, dynamic> json) {
    return SedeDisponible(
      id: int.parse(json['idsede'].toString()),
      nombre: json['nombre'] as String,
      ciudad: json['ciudad']?.toString(),
      direccion: json['direccion']?.toString(),
    );
  }
}
