import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';

class DashboardState {
  final bool isLoading;
  final int solicitudesPendientes;
  final int creditosActivos;
  final int solicitudesAprobadas;
  final int solicitudesRechazadas;
  final double creditoLineaTotal;
  final double creditoUsado;
  final double? proximaCuotaMonto;
  final DateTime? proximaCuotaFecha;
  final int notificacionesNoLeidas;
  final String? error;
  final List<dynamic> movimientos;
  final List<dynamic> cuentas;
  final double saldoDisponible;

  double get porcentajeUsado =>
      creditoLineaTotal > 0 ? (creditoUsado / creditoLineaTotal) * 100 : 0;

  double get creditoDisponible => creditoLineaTotal - creditoUsado;

  const DashboardState({
    this.isLoading = false,
    this.solicitudesPendientes = 0,
    this.creditosActivos = 0,
    this.solicitudesAprobadas = 0,
    this.solicitudesRechazadas = 0,
    this.creditoLineaTotal = 0,
    this.creditoUsado = 0,
    this.proximaCuotaMonto,
    this.proximaCuotaFecha,
    this.notificacionesNoLeidas = 0,
    this.error,
    this.movimientos = const [],
    this.cuentas = const [],
    this.saldoDisponible = 0,
  });
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final ApiService _api;

  DashboardNotifier(this._api) : super(const DashboardState(isLoading: true)) {
    refresh();
  }

  Future<void> refresh() async {
    state = const DashboardState(isLoading: true);
    try {
      final creditos = await _api.getCreditos();
      if (!mounted) return;
      final notificaciones = await _api.getNotificaciones();
      if (!mounted) return;
      final cuentas = await _api.getCuentas();
      if (!mounted) return;
      final movimientos = await _api.getMovimientos(limit: 5);
      if (!mounted) return;

      int pend = 0, aprob = 0, rech = 0, activos = 0;
      double lineaTotal = 0, usado = 0;

      for (final c in creditos) {
        final est = c['estado'] as String? ?? '';
        if (est == 'ACTIVO' || est == 'DESEMBOLSADO') {
          activos++;
          lineaTotal += (c['monto_desembolsado'] ?? 0).toDouble();
          usado += (c['saldo_capital'] ?? 0).toDouble();
        }
      }

      final noLeidas = notificaciones.where((n) => n['leida'] == false).length;
      final saldoTotal = cuentas.fold<double>(0, (s, c) => s + ((c['saldo_capital'] ?? c['saldo'] ?? 0).toDouble()));

      state = DashboardState(
        solicitudesPendientes: pend,
        creditosActivos: activos,
        solicitudesAprobadas: aprob,
        solicitudesRechazadas: rech,
        creditoLineaTotal: lineaTotal,
        creditoUsado: usado,
        notificacionesNoLeidas: noLeidas,
        movimientos: movimientos,
        cuentas: cuentas,
        saldoDisponible: saldoTotal,
      );
    } catch (e) {
      if (!mounted) return;
      state = DashboardState(error: 'Error al cargar datos');
    }
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier(ApiService());
});
