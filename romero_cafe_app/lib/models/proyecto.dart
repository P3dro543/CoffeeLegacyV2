class Proyecto {
  final int idProyecto;
  final String nombre;
  final String descripcion;
  final DateTime fechaInicio;
  final DateTime? fechaFin;

  Proyecto({
    required this.idProyecto,
    required this.nombre,
    required this.descripcion,
    required this.fechaInicio,
    this.fechaFin,
  });

  factory Proyecto.fromJson(Map<String, dynamic> json) {
    return Proyecto(
      idProyecto: json['idProyecto'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String,
      fechaInicio: DateTime.parse(json['fechaInicio'] as String),
      fechaFin: json['fechaFin'] != null 
          ? DateTime.parse(json['fechaFin'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idProyecto': idProyecto,
      'nombre': nombre,
      'descripcion': descripcion,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaFin': fechaFin?.toIso8601String(),
    };
  }

  bool get estaActivo {
    final ahora = DateTime.now();
    if (fechaFin == null) return true;
    return ahora.isAfter(fechaInicio) && ahora.isBefore(fechaFin!);
  }
}