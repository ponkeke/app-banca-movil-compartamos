import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';

class CuentasState {
  final bool isLoading;
  final List<dynamic> cuentas;
  final String? error;

  const CuentasState({
    this.isLoading = false,
    this.cuentas = const [],
    this.error,
  });
}

class CuentasNotifier extends StateNotifier<CuentasState> {
  final ApiService _api;

  CuentasNotifier(this._api) : super(const CuentasState(isLoading: true)) {
    refresh();
  }

  Future<void> refresh() async {
    state = const CuentasState(isLoading: true);
    try {
      final cuentas = await _api.getCuentas();
      if (!mounted) return;
      state = CuentasState(cuentas: cuentas);
    } catch (e) {
      if (!mounted) return;
      state = CuentasState(error: 'Error al cargar cuentas');
    }
  }
}

final cuentasProvider =
    StateNotifierProvider<CuentasNotifier, CuentasState>((ref) {
  return CuentasNotifier(ApiService());
});
