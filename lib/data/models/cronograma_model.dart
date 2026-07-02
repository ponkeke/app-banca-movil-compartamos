
class CuotaCronograma {
  final String id;
  final int numero;
  final double capital;
  final double interes;
  final double saldo;
  final bool pagada;

  CuotaCronograma({
    required this.id,
    required this.numero,
    required this.capital,
    required this.interes,
    required this.saldo,
    this.pagada = false,
  });

  double get total => capital + interes;

  factory CuotaCronograma.fromMap(Map<String, dynamic> map) => CuotaCronograma(
    id: map['id'] ?? '',
    numero: map['numero'] ?? map['numero_cuota'] ?? map['nro_cuota'] ?? 0,
    capital: (map['capital'] ?? map['monto_capital'] ?? 0).toDouble(),
    interes: (map['interes'] ?? map['monto_interes'] ?? 0).toDouble(),
    saldo: (map['saldo'] ?? 0).toDouble(),
    pagada: map['pagada'] ?? map['estado_cuota'] == 'PAGADA' || false,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'numero': numero,
    'capital': capital,
    'interes': interes,
    'saldo': saldo,
  };
}

class CronogramaModel {
  final String id;
  final String creditoId;
  final List<CuotaCronograma> cuotas;
  final double totalInteres;
  final double totalPagar;
  final DateTime createdAt;

  CronogramaModel({
    required this.id,
    required this.creditoId,
    required this.cuotas,
    required this.totalInteres,
    required this.totalPagar,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory CronogramaModel.fromJson(Map<String, dynamic> map) {
    final rawCuotas = (map['cuotas'] as List? ?? []);
    final cuotasList = rawCuotas
        .map((c) => CuotaCronograma.fromMap(c as Map<String, dynamic>))
        .toList();
    return CronogramaModel(
      id: map['id'] ?? '',
      creditoId: map['credito_id'] ?? '',
      cuotas: cuotasList,
      totalInteres: (map['total_interes'] ?? 0).toDouble(),
      totalPagar: (map['total_pagar'] ?? 0).toDouble(),
      createdAt: DateTime.tryParse(map['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  /// Construct from a flat list of cuota records (API response).
  factory CronogramaModel.fromList(String creditoId, List<dynamic> records) {
    final cuotas = records.map((r) {
      final m = r as Map<String, dynamic>;
      return CuotaCronograma(
        id: m['id'] ?? '',
        numero: (m['nro_cuota'] ?? 1) as int,
        capital: (m['monto_capital'] ?? 0).toDouble(),
        interes: (m['monto_interes'] ?? 0).toDouble(),
        saldo: (m['saldo'] ?? 0).toDouble(),
        pagada: (m['estado_cuota'] as String? ?? '').toUpperCase() == 'PAGADA',
      );
    }).toList();
    final totalPagar = cuotas.fold(0.0, (s, c) => s + c.total);
    final totalInteres = cuotas.fold(0.0, (s, c) => s + c.interes);
    return CronogramaModel(
      id: creditoId,
      creditoId: creditoId,
      cuotas: cuotas,
      totalInteres: totalInteres,
      totalPagar: totalPagar,
    );
  }

  Map<String, dynamic> toMap() => {
    'credito_id': creditoId,
    'cuotas': cuotas.map((c) => c.toMap()).toList(),
    'total_interes': totalInteres,
    'total_pagar': totalPagar,
    'created_at': createdAt,
  };
}
