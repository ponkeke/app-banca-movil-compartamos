
class ClienteModel {
  final String id;
  final String tipoDocumento;
  final String numeroDocumento;
  final String nombres;
  final String apellidos;
  final String? email;
  final String? telefono;
  final String? direccion;
  final String? ruc;
  final String? nombreNegocio;
  final String? rubroNegocio;
  final double? ingresosDeclarados;
  final String? historialCrediticio;
  final int? scoreCrediticio;
  final bool activo;
  final DateTime createdAt;

  ClienteModel({
    required this.id,
    this.tipoDocumento = 'DNI',
    required this.numeroDocumento,
    required this.nombres,
    required this.apellidos,
    this.email,
    this.telefono,
    this.direccion,
    this.ruc,
    this.nombreNegocio,
    this.rubroNegocio,
    this.ingresosDeclarados,
    this.historialCrediticio,
    this.scoreCrediticio,
    this.activo = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get nombreCompleto => '$nombres $apellidos';

  factory ClienteModel.fromJson(Map<String, dynamic> map) {
    return ClienteModel(
      id: (map['id'] ?? '').toString(),
      numeroDocumento: (map['numero_documento'] ?? map['dni'] ?? '') as String,
      nombres: map['nombres'] ?? '',
      apellidos: map['apellidos'] ?? '',
      email: map['email'],
      telefono: map['telefono'],
      direccion: map['direccion'],
      activo: map['activo'] ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
    'tipo_documento': tipoDocumento,
    'numero_documento': numeroDocumento,
    'nombres': nombres,
    'apellidos': apellidos,
    'email': email,
    'telefono': telefono,
    'direccion': direccion,
    'ruc': ruc,
    'nombre_negocio': nombreNegocio,
    'rubro_negocio': rubroNegocio,
    'ingresos_declarados': ingresosDeclarados,
    'historial_crediticio': historialCrediticio,
    'score_crediticio': scoreCrediticio,
    'activo': activo,
    'created_at': createdAt,
  };
}
