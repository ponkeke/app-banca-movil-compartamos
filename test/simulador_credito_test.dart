import 'package:flutter_test/flutter_test.dart';
import 'package:app_banca_movil_compartamos/core/utils/simulador_credito.dart';

void main() {
  group('SimuladorCredito', () {
    test('cuotaMensual calcula fórmula francés correctamente', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      final cuota = sim.cuotaMensual;
      expect(cuota, closeTo(945.60, 0.01));
    });

    test('totalPagar = cuotaMensual * plazoMeses', () {
      final sim = SimuladorCredito(monto: 5000, plazoMeses: 6, tea: 0.18);
      expect(sim.totalPagar, closeTo(sim.cuotaMensual * 6, 0.01));
    });

    test('totalInteres = totalPagar - monto', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      expect(sim.totalInteres, closeTo(sim.totalPagar - 10000, 0.01));
    });

    test('generarCronograma devuelve n cuotas', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      final cronograma = sim.generarCronograma();
      expect(cronograma.length, 12);
    });

    test('generarCronograma saldo final ~0', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      final cronograma = sim.generarCronograma();
      expect(cronograma.last['saldo'], 0);
    });

    test('generarCronograma cuotas constantes', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      final cronograma = sim.generarCronograma();
      final cuotas = cronograma.map((c) => c['cuota'] as double).toSet();
      expect(cuotas.length, 1);
    });

    test('tasaMensual = tea / 12', () {
      final sim = SimuladorCredito(monto: 10000, plazoMeses: 12, tea: 0.24);
      expect(sim.tasaMensual, 0.02);
    });
  });

  group('SimuladorCredito.evaluar', () {
    test('aprueba cuando cuota <= 30% ingresos e historial bueno', () {
      final result = SimuladorCredito.evaluar(
        monto: 10000,
        plazoMeses: 12,
        ingresosMensuales: 5000,
        historialCrediticio: 'Bueno',
      );
      expect(result['aprobado'], true);
      expect(result['motivos'], isEmpty);
    });

    test('rechaza cuando cuota > 30% ingresos', () {
      final result = SimuladorCredito.evaluar(
        monto: 100000,
        plazoMeses: 12,
        ingresosMensuales: 2000,
        historialCrediticio: null,
      );
      expect(result['aprobado'], false);
      expect(result['motivos'], isNotEmpty);
    });

    test('rechaza cuando historial es negativo', () {
      final result = SimuladorCredito.evaluar(
        monto: 5000,
        plazoMeses: 12,
        ingresosMensuales: 5000,
        historialCrediticio: 'Negativo',
      );
      expect(result['aprobado'], false);
      expect(result['motivos'], anyElement(contains('negativo')));
    });

    test('rechaza cuando monto <= 0', () {
      final result = SimuladorCredito.evaluar(
        monto: 0,
        plazoMeses: 12,
        ingresosMensuales: 5000,
        historialCrediticio: null,
      );
      expect(result['aprobado'], false);
    });

    test('rechaza cuando plazo < 3 o > 72', () {
      final result = SimuladorCredito.evaluar(
        monto: 10000,
        plazoMeses: 1,
        ingresosMensuales: 5000,
        historialCrediticio: null,
      );
      expect(result['aprobado'], false);
    });

    test('ratio calculado correctamente', () {
      final result = SimuladorCredito.evaluar(
        monto: 10000,
        plazoMeses: 12,
        ingresosMensuales: 5000,
        historialCrediticio: null,
      );
      final cuota = result['cuota'] as double;
      final ratio = result['ratio'] as double;
      expect(ratio, closeTo(cuota / 5000 * 100, 0.1));
    });
  });
}
