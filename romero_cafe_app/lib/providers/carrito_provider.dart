import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../models/carrito.dart';

class CarritoProvider with ChangeNotifier {
  CarritoCompleto? _carritoCompleto;
  bool _isLoading = false;
  String? _errorMessage;
  int _cantidadTotal = 0;
  
   Map<String, dynamic>? _promocionAplicada;
  bool _validandoCodigo = false;

  CarritoCompleto? get carritoCompleto => _carritoCompleto;
  List<DetalleCarrito> get productos => _carritoCompleto?.productos ?? [];
  double get total => _carritoCompleto?.carrito.total ?? 0.0;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get cantidadTotal => _cantidadTotal;
  bool get tieneProductos => productos.isNotEmpty;
  Map<String, dynamic>? get promocionAplicada => _promocionAplicada;
  bool get validandoCodigo => _validandoCodigo;
  
   double get descuento {
    if (_promocionAplicada == null) return 0.0;
    final porcentaje = (_promocionAplicada!['descuento'] as num).toDouble();
    return total * (porcentaje / 100);
  }
  
   double get totalConDescuento {
    return total - descuento;
  }

   Future<void> cargarCarrito(int idUsuario) async {
    print('🔵 [CarritoProvider] Cargando carrito para usuario $idUsuario');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.carrito}/$idUsuario'),
        headers: ApiConfig.headers,
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['message'] == 'Carrito vacío') {
          print('⚠️ Carrito vacío');
          _carritoCompleto = null;
        } else {
          print('✅ Carrito obtenido con ${data['productos'].length} productos');
          _carritoCompleto = CarritoCompleto.fromJson(data);
        }
        
        _actualizarCantidadTotal();
        _errorMessage = null;
      } else {
        print('❌ Error: ${response.statusCode}');
        _carritoCompleto = null;
        _errorMessage = 'Error al cargar carrito';
      }
    } catch (e) {
      print('❌ [CarritoProvider] Error al cargar carrito: $e');
      _errorMessage = 'Error al cargar el carrito';
      _carritoCompleto = null;
      _cantidadTotal = 0;
    }

    _isLoading = false;
    notifyListeners();
  }

   Future<bool> agregarProducto({
    required int idUsuario,
    required int idProducto,
    int cantidad = 1,
  }) async {
    print('🔵 [CarritoProvider] Agregando producto $idProducto');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.carrito),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'idUsuario': idUsuario,
          'idProducto': idProducto,
          'cantidad': cantidad,
        }),
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response Body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('✅ Producto agregado exitosamente');
         await cargarCarrito(idUsuario);
        return true;
      } else {
        print('❌ Error: ${data['message']}');
        _errorMessage = data['message'] ?? 'Error al agregar';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ [CarritoProvider] Exception: $e');
      _errorMessage = 'Error al agregar producto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

   void _actualizarCantidadTotal() {
    try {
      if (_carritoCompleto != null && productos.isNotEmpty) {
        _cantidadTotal = productos.fold<int>(
          0, 
          (sum, item) => sum + item.cantidad
        );
        print('🔵 [CarritoProvider] Cantidad total actualizada: $_cantidadTotal');
      } else {
        _cantidadTotal = 0;
        print('🔵 [CarritoProvider] Carrito vacío, cantidad = 0');
      }
    } catch (e) {
      print('❌ [CarritoProvider] Error al calcular cantidad total: $e');
      _cantidadTotal = 0;
    }
  }

   bool productoEnCarrito(int idProducto) {
    try {
      return productos.any((item) => 
        item.idProducto != null && item.idProducto == idProducto
      );
    } catch (e) {
      print('❌ [CarritoProvider] Error en productoEnCarrito: $e');
      return false;
    }
  }

   void limpiarCarrito() {
    print('🔵 [CarritoProvider] Limpiando carrito');
    _carritoCompleto = null;
    _cantidadTotal = 0;
    _errorMessage = null;
    _promocionAplicada = null;
    notifyListeners();
  }

   Future<Map<String, dynamic>> aplicarPromocion(String codigo) async {
    if (codigo.trim().isEmpty) {
      return {
        'success': false,
        'message': 'Por favor ingrese un código'
      };
    }

    print('🎫 [CarritoProvider] Validando código: $codigo');
    
    _validandoCodigo = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/promociones/validar/${codigo.trim().toUpperCase()}'),
        headers: ApiConfig.headers,
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response: ${response.body}');

      _validandoCodigo = false;

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
         final promocionData = data['promocion'];
        final descuentoValue = promocionData['descuento'];
        
         double descuento;
        if (descuentoValue is num) {
          descuento = descuentoValue.toDouble();
        } else if (descuentoValue is String) {
          descuento = double.parse(descuentoValue);
        } else {
          descuento = 0.0;
        }

        _promocionAplicada = {
          'idPromocion': promocionData['idPromocion'],
          'nombre': promocionData['nombre'],
          'descripcion': promocionData['descripcion'],
          'descuento': descuento,
          'codigo': promocionData['codigo'],
        };
        
        print('✅ Promoción aplicada: ${_promocionAplicada!['nombre']}');
        print('   Descuento: ${_promocionAplicada!['descuento']}%');
        notifyListeners();
        return {
          'success': true,
          'message': data['message'] ?? 'Código aplicado correctamente'
        };
      } else {
        notifyListeners();
        return {
          'success': false,
          'message': data['message'] ?? 'Código no válido'
        };
      }
    } catch (e) {
      print('❌ Error al validar código: $e');
      _validandoCodigo = false;
      notifyListeners();
      return {
        'success': false,
        'message': 'Error al validar el código'
      };
    }
  }


  void removerPromocion() {
    print(' [CarritoProvider] Removiendo promoción');
    _promocionAplicada = null;
    notifyListeners();
  }

  Future<bool> actualizarCantidad({
    required int idDetalle,
    required int nuevaCantidad,
    required int idUsuario,
  }) async {
    print(' [CarritoProvider] Actualizando cantidad del detalle $idDetalle a $nuevaCantidad');
    
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.carrito}/detalle/$idDetalle'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'cantidad': nuevaCantidad,
        }),
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print(' Cantidad actualizada');
         await cargarCarrito(idUsuario);
        return true;
      } else {
        print(' Error: ${data['message']}');
        _errorMessage = data['message'] ?? 'Error al actualizar';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print(' Exception: $e');
      _errorMessage = 'Error al actualizar cantidad';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

 
  Future<bool> eliminarProducto({
    required int idDetalle,
    required int idUsuario,
  }) async {
    print('🗑️ [CarritoProvider] Eliminando producto detalle $idDetalle');
    
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.carrito}/detalle/$idDetalle'),
        headers: ApiConfig.headers,
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print(' Producto eliminado');
         await cargarCarrito(idUsuario);
        return true;
      } else {
        print(' Error: ${data['message']}');
        _errorMessage = data['message'] ?? 'Error al eliminar';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print(' Exception: $e');
      _errorMessage = 'Error al eliminar producto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }


  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}