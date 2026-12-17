class Servicio {
  final int id;
  final int idTipoServicio;
  final String nombre;
  final String? precio;
  final String? prerequisitos;

  const Servicio({
    required this.id,
    required this.idTipoServicio,
    required this.nombre,
    this.precio,
    this.prerequisitos,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      id: int.parse(json['idservicio'].toString()),
      idTipoServicio: int.parse(json['idtiposervicio'].toString()),
      nombre: json['nombre'] as String,
      precio: json['precio']?.toString(),
      prerequisitos: json['prerequisitos']?.toString(),
    );
  }
}
