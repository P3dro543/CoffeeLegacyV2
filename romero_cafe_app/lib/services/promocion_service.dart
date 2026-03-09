import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/promocion.dart';

class PromocionService {
   Future<List<Promocion>> obtenerPromociones() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.promociones),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Promocion.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error al obtener promociones: $e');
      return [];
    }
  }

   Future<List<Promocion>> obtenerPromocionesActivas() async {
    final promociones = await obtenerPromociones();
    return promociones.where((p) => p.estaActiva).toList();
  }

   Future<Promocion?> obtenerPromocionPorId(int idPromocion) async {
    try {
      final promociones = await obtenerPromociones();
      return promociones.firstWhere(
        (p) => p.idPromocion == idPromocion,
        orElse: () => throw Exception('Promoción no encontrada'),
      );
    } catch (e) {
      return null;
    }
  }

   double calcularPrecioConDescuento(double precioOriginal, double descuento) {
    return precioOriginal - (precioOriginal * descuento / 100);
  }

   List<Promocion> ordenarPorDescuento(List<Promocion> promociones) {
    final lista = List<Promocion>.from(promociones);
    lista.sort((a, b) => b.descuento.compareTo(a.descuento));
    return lista;
  }

   List<Promocion> obtenerProximasAVencer(List<Promocion> promociones) {
    return promociones.where((p) => p.diasRestantes <= 7 && p.diasRestantes > 0).toList();
  }
}