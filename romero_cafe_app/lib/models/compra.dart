class Compra {
  final int idCompra;
  final int idUsuario;
  final DateTime fechaCompra;
  final double total;
  final int? idPromocion;

  Compra({
    required this.idCompra,
    required this.idUsuario,
    required this.fechaCompra,
    required this.total,
    this.idPromocion,
  });

  factory Compra.fromJson(Map<String, dynamic> json) {
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return Compra(
      idCompra: json['idCompra'] as int,
      idUsuario: json['idUsuario'] as int,
      fechaCompra: DateTime.parse(json['fechaCompra'] as String),
      total: parseNumero(json['total']),
      idPromocion: json['idPromocion'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idCompra': idCompra,
      'idUsuario': idUsuario,
      'fechaCompra': fechaCompra.toIso8601String(),
      'total': total,
      'idPromocion': idPromocion,
    };
  }
}

class DetalleCompra {
  final int idDetalleCompra;
  final int idCompra;
  final int idProducto;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  DetalleCompra({
    required this.idDetalleCompra,
    required this.idCompra,
    required this.idProducto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory DetalleCompra.fromJson(Map<String, dynamic> json) {
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return DetalleCompra(
      idDetalleCompra: json['idDetalleCompra'] as int,
      idCompra: json['idCompra'] as int,
      idProducto: json['idProducto'] as int,
      cantidad: json['cantidad'] as int,
      precioUnitario: parseNumero(json['precioUnitario']),
      subtotal: parseNumero(json['subtotal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idDetalleCompra': idDetalleCompra,
      'idCompra': idCompra,
      'idProducto': idProducto,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
      'subtotal': subtotal,
    };
  }
}