
class SolicitudCreditoModel {
  final String id;
  final String clienteId;
  final double monto;
  final int plazoMeses;
  final double tasa;
  final double cuota;
  final String destino;
  final double ingresos;
  final String? ruc;
  final String? nombreNegocio;
  final String? rubroNegocio;
  final String estado;
  final String? motivoRechazo;
  final DateTime createdAt;

  SolicitudCreditoModel({
    required this.id,
    required this.clienteId,
    required this.monto,
    required this.plazoMeses,
    required this.tasa,
    required this.cuota,
    required this.destino,
    required this.ingresos,
    this.ruc,
    this.nombreNegocio,
    this.rubroNegocio,
    this.estado = 'PENDIENTE',
    this.motivoRechazo,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory SolicitudCreditoModel.fromJson(Map<String, dynamic> map) {
    return SolicitudCreditoModel(
      id: map['id'] ?? '',
      clienteId: map['cliente_id'] ?? '',
      monto: (map['monto_solicitado'] ?? map['monto'] ?? 0).toDouble(),
      plazoMeses: map['plazo'] ?? 12,
      tasa: (map['tasa'] ?? 0).toDouble(),
      cuota: (map['cuota_estimada'] ?? map['cuota'] ?? 0).toDouble(),
      destino: map['destino'] ?? '',
      ingresos: (map['ingresos_declarados'] ?? map['ingresos'] ?? 0).toDouble(),
      ruc: map['ruc'],
      nombreNegocio: map['nombre_negocio'],
      rubroNegocio: map['rubro_negocio'],
      estado: map['estado'] ?? 'PENDIENTE',
      motivoRechazo: map['motivo_rechazo'],
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'cliente_id': clienteId,
    'monto': monto,
    'plazo': plazoMeses,
    'tasa': tasa,
    'cuota': cuota,
    'destino': destino,
    'ingresos': ingresos,
    'ruc': ruc,
    'nombre_negocio': nombreNegocio,
    'rubro_negocio': rubroNegocio,
    'estado': estado,
    'motivo_rechazo': motivoRechazo,
    'created_at': createdAt,
  };
}
