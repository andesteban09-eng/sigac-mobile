class TipoServicio {
  final int id;
  final String nombre;
  final String? descripcion;

  const TipoServicio({
    required this.id,
    required this.nombre,
    this.descripcion,
  });

  factory TipoServicio.fromJson(Map<String, dynamic> json) {
    return TipoServicio(
      id: int.parse(json['idtiposervicio'].toString()),
      nombre: json['nombre'] as String,
      descripcion: json['descripcion']?.toString(),
    );
  }
}
