import 'package:flutter_test/flutter_test.dart';
import 'package:app_banca_movil_compartamos/core/utils/simulador_credito.dart';

void main() {
  test('SimuladorCredito con valores por defecto', () {
    final sim = SimuladorCredito(monto: 1000, plazoMeses: 6);
    expect(sim.cuotaMensual, greaterThan(0));
    expect(sim.totalPagar, greaterThan(sim.monto));
    expect(sim.generarCronograma().length, 6);
  });
}
