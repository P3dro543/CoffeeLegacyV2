import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/proyecto.dart';

class ProyectoService {
   Future<List<Proyecto>> obtenerProyectos() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConfig.proyectos),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Proyecto.fromJson(json)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error al obtener proyectos: $e');
      return [];
    }
  }

   Future<List<Proyecto>> obtenerProyectosActivos() async {
    final proyectos = await obtenerProyectos();
    return proyectos.where((p) => p.estaActivo).toList();
  }

   Future<Proyecto?> obtenerProyectoPorId(int idProyecto) async {
    try {
      final proyectos = await obtenerProyectos();
      return proyectos.firstWhere(
        (p) => p.idProyecto == idProyecto,
        orElse: () => throw Exception('Proyecto no encontrado'),
      );
    } catch (e) {
      return null;
    }
  }

   List<Proyecto> ordenarPorFecha(List<Proyecto> proyectos) {
    final lista = List<Proyecto>.from(proyectos);
    lista.sort((a, b) => b.fechaInicio.compareTo(a.fechaInicio));
    return lista;
  }

   List<Proyecto> buscarProyectos(List<Proyecto> proyectos, String query) {
    final queryLower = query.toLowerCase();
    return proyectos.where((p) {
      return p.nombre.toLowerCase().contains(queryLower) ||
             p.descripcion.toLowerCase().contains(queryLower);
    }).toList();
  }
}