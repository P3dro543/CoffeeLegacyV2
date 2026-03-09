class ApiConfig {
  //url para el bac
  static const String baseUrl = 'http://localhost:3000';
  
  
  
  
  static const String authRegister = '$baseUrl/api/auth/register';   
  static const String authLogin = '$baseUrl/api/auth/login';         
  
   
  static const String productos = '$baseUrl/api/producto';          
  
 
  static const String carrito = '$baseUrl/api/carrito';             
  
 
  static const String compras = '$baseUrl/api/compra';              
  
   static const String promociones = '$baseUrl/api/promociones';
  
 
  static const String proyectos = '$baseUrl/api/proyectos';
  
  
  static const String origenes = '$baseUrl/api/origen';             
  
 
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
  };
  
  
  static Map<String, String> headersWithToken(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };
}