import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class AuthService {
   static const String _tokenKey = 'auth_token';
   static const String _userIdKey = 'user_id';

   Future<Map<String, dynamic>> register({
    required String nombre,
    required String correo,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authRegister),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'nombre': nombre,
          'correo': correo,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Error al registrar'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

   Future<Map<String, dynamic>> login({
    required String correo,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.authLogin),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'correo': correo,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
         final token = data['token'];
        await _saveToken(token);
        
        return {
          'success': true,
          'message': data['message'],
          'token': token,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al iniciar sesión',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

   Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

   Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
  }

   Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

   Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

   Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

   Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
  }

   int? decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final data = jsonDecode(decoded);

      return data['idUsuario'] as int?;
    } catch (e) {
      return null;
    }
  }

   Future<Map<String, dynamic>> getProfile(int idUsuario) async {
    try {
      print('🔵 [AuthService] Obteniendo perfil del usuario $idUsuario');
      
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/auth/profile/$idUsuario'),
        headers: ApiConfig.headers,
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Perfil obtenido');
        return {'success': true, 'data': data};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['message'] ?? 'Error al obtener perfil'};
      }
    } catch (e) {
      print('❌ Error en getProfile: $e');
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  // Actualizar perfil del usuario
  Future<Map<String, dynamic>> updateProfile({
    required int idUsuario,
    required String nombre,
    String? telefono,
    String? direccion,
  }) async {
    try {
      print('🔵 [AuthService] Actualizando perfil del usuario $idUsuario');
      
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/auth/profile/$idUsuario'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'nombre': nombre,
          'telefono': telefono,
          'direccion': direccion,
        }),
      );

      print('   Status Code: ${response.statusCode}');
      print('   Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        print('✅ Perfil actualizado');
        return {'success': true, 'message': data['message']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Error al actualizar'};
      }
    } catch (e) {
      print('❌ Error en updateProfile: $e');
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }
}