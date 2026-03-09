class Carrito {
  final int idCarrito;
  final int idUsuario;
  final DateTime fechaCreacion;
  final double total;

  Carrito({
    required this.idCarrito,
    required this.idUsuario,
    required this.fechaCreacion,
    required this.total,
  });

  factory Carrito.fromJson(Map<String, dynamic> json) {
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return Carrito(
      idCarrito: json['idCarrito'] as int,
      idUsuario: json['idUsuario'] as int,
      fechaCreacion: DateTime.parse(json['fechaCreacion'] as String),
      total: parseNumero(json['total']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idCarrito': idCarrito,
      'idUsuario': idUsuario,
      'fechaCreacion': fechaCreacion.toIso8601String(),
      'total': total,
    };
  }
}

class DetalleCarrito {
  final int idDetalle;
  final int? idCarrito;   
  final int? idProducto;   
  final String nombre;
  final double precio;
  final int cantidad;
  final double subtotal;

  DetalleCarrito({
    required this.idDetalle,
    this.idCarrito,   
    this.idProducto,   
    required this.nombre,
    required this.precio,
    required this.cantidad,
    required this.subtotal,
  });

  factory DetalleCarrito.fromJson(Map<String, dynamic> json) {
    // Función helper para convertir precios
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return DetalleCarrito(
      idDetalle: json['idDetalle'] as int,
      idCarrito: json['idCarrito'] as int?,  
      idProducto: json['idProducto'] as int?,  
      nombre: json['nombre'] as String,
      precio: parseNumero(json['precio']),
      cantidad: json['cantidad'] as int,
      subtotal: parseNumero(json['subtotal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idDetalle': idDetalle,
      if (idCarrito != null) 'idCarrito': idCarrito,
      if (idProducto != null) 'idProducto': idProducto,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
      'subtotal': subtotal,
    };
  }
}

 
class CarritoCompleto {
  final Carrito carrito;
  final List<DetalleCarrito> productos;

  CarritoCompleto({
    required this.carrito,
    required this.productos,
  });

  factory CarritoCompleto.fromJson(Map<String, dynamic> json) {
    return CarritoCompleto(
      carrito: Carrito.fromJson(json['carrito'] as Map<String, dynamic>),
      productos: (json['productos'] as List)
          .map((item) => DetalleCarrito.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}