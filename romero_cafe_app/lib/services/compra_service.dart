import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/compra.dart';

class CompraService {
   Future<Map<String, dynamic>> procesarCompra({
    required int idUsuario,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.compras),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'idUsuario': idUsuario,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Error al procesar compra'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

   Future<List<Compra>> obtenerComprasUsuario(int idUsuario) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.compras}/usuario/$idUsuario'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Compra.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error al obtener compras: $e');
      return [];
    }
  }

   List<Compra> ordenarPorFecha(List<Compra> compras) {
    final lista = List<Compra>.from(compras);
    lista.sort((a, b) => b.fechaCompra.compareTo(a.fechaCompra));
    return lista;
  }

   double calcularTotalGastado(List<Compra> compras) {
    return compras.fold(0.0, (sum, compra) => sum + compra.total);
  }

   List<Compra> filtrarPorFechas(
    List<Compra> compras,
    DateTime inicio,
    DateTime fin,
  ) {
    return compras.where((compra) {
      return compra.fechaCompra.isAfter(inicio) &&
             compra.fechaCompra.isBefore(fin);
    }).toList();
  }
}