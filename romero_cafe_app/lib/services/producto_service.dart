import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/producto.dart';

class ProductoService {
   Future<List<Producto>> obtenerProductos() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.productos),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Producto.fromJson(json)).toList();
      } else {
        throw Exception('Error al obtener productos');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

   Future<Producto?> obtenerProductoPorId(int idProducto) async {
    try {
      final productos = await obtenerProductos();
      return productos.firstWhere(
        (p) => p.idProducto == idProducto,
        orElse: () => throw Exception('Producto no encontrado'),
      );
    } catch (e) {
      return null;
    }
  }

 
  List<Producto> filtrarDisponibles(List<Producto> productos) {
    return productos.where((p) => p.disponibilidad).toList();
  }

   
  List<Producto> buscarProductos(List<Producto> productos, String query) {
    final queryLower = query.toLowerCase();
    return productos.where((p) {
      return p.nombre.toLowerCase().contains(queryLower) ||
             (p.region?.toLowerCase().contains(queryLower) ?? false);
    }).toList();
  }

  
  List<Producto> ordenarPorPrecio(List<Producto> productos, {bool ascendente = true}) {
    final lista = List<Producto>.from(productos);
    lista.sort((a, b) => ascendente 
        ? a.precio.compareTo(b.precio) 
        : b.precio.compareTo(a.precio));
    return lista;
  }
}