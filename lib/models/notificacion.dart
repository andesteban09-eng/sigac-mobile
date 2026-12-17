class Notificacion {
  final String id;
  final String tipo;
  final String titulo;
  final String mensaje;
  final int? idCita;
  final bool leida;
  final DateTime? leidaEn;
  final DateTime creadaEn;
  final Map<String, dynamic> datos;

  const Notificacion({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    required this.idCita,
    required this.leida,
    required this.leidaEn,
    required this.creadaEn,
    required this.datos,
  });

  factory Notificacion.fromJson(Map<String, dynamic> json) {
    return Notificacion(
      id: json['id'] as String,
      tipo: json['tipo'] as String,
      titulo: json['titulo'] as String,
      mensaje: json['mensaje'] as String,
      idCita: json['idcita'] as int?,
      leida: json['leida'] as bool,
      leidaEn: json['leida_en'] == null
          ? null
          : DateTime.parse(json['leida_en'] as String),
      creadaEn: DateTime.parse(json['creada_en'] as String),
      datos: Map<String, dynamic>.unmodifiable(
        json['datos'] as Map<String, dynamic>,
      ),
    );
  }
}
