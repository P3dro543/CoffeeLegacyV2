class Promocion {
  final int idPromocion;
  final String nombre;
  final String descripcion;
  final double descuento;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  Promocion({
    required this.idPromocion,
    required this.nombre,
    required this.descripcion,
    required this.descuento,
    required this.fechaInicio,
    required this.fechaFin,
  });

  factory Promocion.fromJson(Map<String, dynamic> json) {
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return Promocion(
      idPromocion: json['idPromocion'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String,
      descuento: parseNumero(json['descuento']),
      fechaInicio: DateTime.parse(json['fechaInicio'] as String),
      fechaFin: DateTime.parse(json['fechaFin'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idPromocion': idPromocion,
      'nombre': nombre,
      'descripcion': descripcion,
      'descuento': descuento,
      'fechaInicio': fechaInicio.toIso8601String(),
      'fechaFin': fechaFin.toIso8601String(),
    };
  }

  bool get estaActiva {
    final ahora = DateTime.now();
    return ahora.isAfter(fechaInicio) && ahora.isBefore(fechaFin);
  }

  int get diasRestantes {
    final ahora = DateTime.now();
    if (ahora.isAfter(fechaFin)) return 0;
    return fechaFin.difference(ahora).inDays;
  }
}