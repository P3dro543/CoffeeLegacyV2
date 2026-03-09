class Usuario {
  final int idUsuario;
  final String nombre;
  final String correo;
  final String? telefono;
  final String? direccion;
  final DateTime? fechaRegistro;

  Usuario({
    required this.idUsuario,
    required this.nombre,
    required this.correo,
    this.telefono,
    this.direccion,
    this.fechaRegistro,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['idUsuario'] as int,
      nombre: json['nombre'] as String,
      correo: json['correo'] as String,
      telefono: json['telefono'] as String?,
      direccion: json['direccion'] as String?,
      fechaRegistro: json['fechaRegistro'] != null 
          ? DateTime.parse(json['fechaRegistro'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'nombre': nombre,
      'correo': correo,
      'telefono': telefono,
      'direccion': direccion,
      'fechaRegistro': fechaRegistro?.toIso8601String(),
    };
  }


  Usuario copyWith({
    int? idUsuario,
    String? nombre,
    String? correo,
    String? telefono,
    String? direccion,
    DateTime? fechaRegistro,
  }) {
    return Usuario(
      idUsuario: idUsuario ?? this.idUsuario,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }
}