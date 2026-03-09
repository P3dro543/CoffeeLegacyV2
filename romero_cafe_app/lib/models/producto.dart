import 'origen_cafe.dart';

class Producto {
  final int idProducto;
  final String nombre;
  final double precio;
  final bool disponibilidad;
  final String? imagen;
  final int idOrigen;
  
  final String? region;
  final String? proceso;
  final String? tipoGrano;

  Producto({
    required this.idProducto,
    required this.nombre,
    required this.precio,
    required this.disponibilidad,
    this.imagen,
    required this.idOrigen,
    this.region,
    this.proceso,
    this.tipoGrano,
  });

   
  factory Producto.fromJson(Map<String, dynamic> json) {
    double parsePrecio(dynamic precio) {
      if (precio is num) return precio.toDouble();
      if (precio is String) return double.parse(precio);
      return 0.0;
    }

    return Producto(
      idProducto: json['idProducto'] as int,
      nombre: json['nombre'] as String,
      precio: parsePrecio(json['precio']),
      disponibilidad: json['disponibilidad'] == 1 || json['disponibilidad'] == true,
      imagen: json['imagen'] as String?,
      idOrigen: json['idOrigen'] as int,
      region: json['region'] as String?,
      proceso: json['proceso'] as String?,
      tipoGrano: json['tipoGrano'] as String?,
    );
  }

   
  Map<String, dynamic> toJson() {
    return {
      'idProducto': idProducto,
      'nombre': nombre,
      'precio': precio,
      'disponibilidad': disponibilidad,
      'imagen': imagen,
      'idOrigen': idOrigen,
      'region': region,
      'proceso': proceso,
      'tipoGrano': tipoGrano,
    };
  }

   
  OrigenCafe? get origen {
    if (region != null && proceso != null && tipoGrano != null) {
      return OrigenCafe(
        idOrigen: idOrigen,
        region: region!,
        proceso: proceso!,
        tipoGrano: tipoGrano!,
      );
    }
    return null;
  }
}