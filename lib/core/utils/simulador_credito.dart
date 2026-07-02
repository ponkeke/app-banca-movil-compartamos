import 'dart:math';

class SimuladorCredito {
  final double monto;
  final int plazoMeses;
  final double tea;
  final int? scoreCrediticio;

  static const double tasaBase = 0.25;
  static const double tasaMinima = 0.05;
  static const double tasaMaxima = 0.50;

  SimuladorCredito({
    required this.monto,
    required this.plazoMeses,
    this.tea = 0.25,
    this.scoreCrediticio,
  });

  /// Ajusta la TEA según el score crediticio (0-100)
  double get teaAjustada {
    if (scoreCrediticio == null) return tea;
    double t;
    if (scoreCrediticio! >= 80) {
      t = tea - 0.07;
    } else if (scoreCrediticio! >= 60) {
      t = tea - 0.03;
    } else if (scoreCrediticio! >= 40) {
      t = tea + 0.02;
    } else {
      t = tea + 0.06;
    }
    if (t < tasaMinima) t = tasaMinima;
    if (t > tasaMaxima) t = tasaMaxima;
    return t;
  }

  /// Tasa Efectiva Mensual: (1 + TEA)^(1/12) - 1
  double get tasaMensual {
    final t = teaAjustada;
    if (t <= -1) return 0.0;
    return pow(1 + t, 1 / 12) - 1;
  }

  double get cuotaMensual {
    final r = tasaMensual;
    final n = plazoMeses;
    if (r == 0) return monto / n;
    return monto * (r * pow(1 + r, n)) / (pow(1 + r, n) - 1);
  }

  double get totalPagar => cuotaMensual * plazoMeses;

  double get totalInteres => totalPagar - monto;

  List<Map<String, dynamic>> generarCronograma() {
    final r = tasaMensual;
    final n = plazoMeses;
    final cuota = cuotaMensual;
    final cronograma = <Map<String, dynamic>>[];
    double saldo = monto;

    for (int i = 1; i <= n; i++) {
      final interes = saldo * r;
      final capital = cuota - interes;
      saldo -= capital;
      if (saldo < 0) saldo = 0;
      cronograma.add({
        'numero': i,
        'capital': double.parse(capital.toStringAsFixed(2)),
        'interes': double.parse(interes.toStringAsFixed(2)),
        'cuota': double.parse(cuota.toStringAsFixed(2)),
        'saldo': double.parse(saldo.toStringAsFixed(2)),
      });
    }
    return cronograma;
  }

  Map<String, dynamic> get resumen {
    final cronograma = generarCronograma();
    return {
      'monto': monto,
      'plazo_meses': plazoMeses,
      'tea': tea,
      'tea_aplicada': teaAjustada,
      'tasa_mensual': double.parse(tasaMensual.toStringAsFixed(6)),
      'cuota_mensual': double.parse(cuotaMensual.toStringAsFixed(2)),
      'total_interes': double.parse(totalInteres.toStringAsFixed(2)),
      'total_pagar': double.parse(totalPagar.toStringAsFixed(2)),
      'cronograma': cronograma,
    };
  }

  /// Evalúa si el crédito es viable según ingresos
  static Map<String, dynamic> evaluar({
    required double monto,
    required int plazoMeses,
    required double ingresosMensuales,
    required String? historialCrediticio,
    double tea = 0.25,
    int? scoreCrediticio,
  }) {
    final sim = SimuladorCredito(
      monto: monto, plazoMeses: plazoMeses, tea: tea,
      scoreCrediticio: scoreCrediticio,
    );
    final cuota = sim.cuotaMensual;
    final ratio = cuota / ingresosMensuales;
    final historialNegativo = historialCrediticio?.toLowerCase().contains('negativo') ?? false;

    final errores = <String>[];
    if (ratio > 0.30) {
      errores.add('La cuota ($cuota) excede el 30% de sus ingresos ($ingresosMensuales)');
    }
    if (historialNegativo) {
      errores.add('Su historial crediticio presenta antecedentes negativos');
    }
    if (monto <= 0) {
      errores.add('El monto debe ser mayor a cero');
    }
    if (plazoMeses < 3 || plazoMeses > 72) {
      errores.add('El plazo debe estar entre 3 y 72 meses');
    }

    return {
      'aprobado': errores.isEmpty,
      'motivos': errores,
      'cuota': double.parse(cuota.toStringAsFixed(2)),
      'ratio': double.parse((ratio * 100).toStringAsFixed(1)),
      'tea_aplicada': sim.teaAjustada,
      'score_usado': scoreCrediticio,
      'resumen': sim.resumen,
    };
  }
}
