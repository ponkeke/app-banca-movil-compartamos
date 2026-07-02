
class NotificacionModel {
  final String id;
  final String clienteId;
  final String tipo;
  final String titulo;
  final String mensaje;
  final bool leida;
  final DateTime createdAt;

  NotificacionModel({
    required this.id,
    required this.clienteId,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    this.leida = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory NotificacionModel.fromJson(Map<String, dynamic> map) {
    return NotificacionModel(
      id: map['id'] ?? '',
      clienteId: map['cliente_id'] ?? '',
      tipo: map['tipo'] ?? '',
      titulo: map['titulo'] ?? '',
      mensaje: map['cuerpo'] ?? map['mensaje'] ?? '',
      leida: map['leida'] == true || map['leida'] == 1 || map['leida'] == '1',
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'cliente_id': clienteId,
    'tipo': tipo,
    'titulo': titulo,
    'mensaje': mensaje,
    'leida': leida,
    'created_at': createdAt,
  };
}
