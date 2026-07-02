class CreditoModel {
  final String id;
  final String clienteId;
  final String solicitudId;
  final double monto;
  final int plazoMeses;
  final double tasa;
  final double cuota;
  final String estado;
  final String? motivoRechazo;
  final double? montoDesembolsado;
  final DateTime? fechaDesembolso;
  final DateTime createdAt;

  CreditoModel({
    required this.id,
    required this.clienteId,
    required this.solicitudId,
    required this.monto,
    required this.plazoMeses,
    required this.tasa,
    required this.cuota,
    this.estado = 'PENDIENTE',
    this.motivoRechazo,
    this.montoDesembolsado,
    this.fechaDesembolso,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory CreditoModel.fromJson(Map<String, dynamic> map) {
    return CreditoModel(
      id: map['id'] ?? '',
      clienteId: map['cliente_id'] ?? '',
      solicitudId: map['solicitud_id'] ?? map['id'] ?? '',
      monto: (map['monto_desembolsado'] ?? map['monto'] ?? 0).toDouble(),
      plazoMeses: map['cuotas_total'] ?? map['plazo_meses'] ?? map['plazo'] ?? 12,
      tasa: (map['tea'] ?? 0).toDouble(),
      cuota: (map['cuota_mensual'] ?? map['cuota'] ?? map['monto_cuota'] ?? 0).toDouble(),
      estado: map['estado'] ?? 'PENDIENTE',
      motivoRechazo: map['motivo_rechazo'],
      montoDesembolsado: (map['monto_desembolsado'] ?? map['monto'] ?? 0).toDouble(),
      fechaDesembolso: DateTime.tryParse(map['fecha_desembolso'] ?? ''),
      createdAt: DateTime.tryParse(map['created_at'] ?? map['fecha_creacion'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'cliente_id': clienteId,
    'solicitud_id': solicitudId,
    'monto': monto,
    'plazo': plazoMeses,
    'tasa': tasa,
    'cuota': cuota,
    'estado': estado,
    'motivo_rechazo': motivoRechazo,
    'monto_desembolsado': montoDesembolsado,
    'fecha_desembolso': fechaDesembolso,
    'created_at': createdAt,
  };
}
