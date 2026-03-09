class OrigenCafe {
  final int idOrigen;
  final String region;
  final String proceso;
  final String tipoGrano;

  OrigenCafe({
    required this.idOrigen,
    required this.region,
    required this.proceso,
    required this.tipoGrano,
  });

  factory OrigenCafe.fromJson(Map<String, dynamic> json) {
    return OrigenCafe(
      idOrigen: json['idOrigen'] as int,
      region: json['region'] as String,
      proceso: json['proceso'] as String,
      tipoGrano: json['tipoGrano'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idOrigen': idOrigen,
      'region': region,
      'proceso': proceso,
      'tipoGrano': tipoGrano,
    };
  }
}