import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/simulador_credito.dart';

class SimuladorState {
  final double monto;
  final int plazoMeses;
  final double tea;
  final Map<String, dynamic>? resultado;

  const SimuladorState({
    this.monto = 5000,
    this.plazoMeses = 12,
    this.tea = 0.25,
    this.resultado,
  });

  SimuladorState copyWith({
    double? monto,
    int? plazoMeses,
    double? tea,
    Map<String, dynamic>? resultado,
  }) => SimuladorState(
    monto: monto ?? this.monto,
    plazoMeses: plazoMeses ?? this.plazoMeses,
    tea: tea ?? this.tea,
    resultado: resultado ?? this.resultado,
  );

  bool get tieneResultado => resultado != null;
}

class SimuladorNotifier extends StateNotifier<SimuladorState> {
  SimuladorNotifier() : super(const SimuladorState());

  void setMonto(double v) {
    state = state.copyWith(monto: v);
    _simular();
  }

  void setPlazo(int v) {
    state = state.copyWith(plazoMeses: v);
    _simular();
  }

  void setTEA(double v) {
    state = state.copyWith(tea: v);
    _simular();
  }

  void _simular() {
    if (state.monto <= 0 || state.plazoMeses < 1) return;
    final sim = SimuladorCredito(
      monto: state.monto,
      plazoMeses: state.plazoMeses,
      tea: state.tea,
    );
    state = state.copyWith(resultado: sim.resumen);
  }

  void reset() => state = const SimuladorState();
}

final simuladorProvider = StateNotifierProvider<SimuladorNotifier, SimuladorState>((ref) {
  return SimuladorNotifier();
});
