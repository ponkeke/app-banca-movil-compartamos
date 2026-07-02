import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';
import '../../data/models/credito_model.dart';
import '../../data/models/cronograma_model.dart';
import '../../data/models/solicitud_model.dart';

class EstadoCreditoState {
  final bool isLoading;
  final List<CreditoModel> creditosActivos;
  final List<SolicitudCreditoModel> solicitudes;
  final CronogramaModel? cronogramaActual;
  final int cuotasPagadas;
  final int totalCuotas;
  final String? error;

  double get progresoCredito =>
      totalCuotas > 0 ? cuotasPagadas / totalCuotas : 0;

  const EstadoCreditoState({
    this.isLoading = false,
    this.creditosActivos = const [],
    this.solicitudes = const [],
    this.cronogramaActual,
    this.cuotasPagadas = 0,
    this.totalCuotas = 0,
    this.error,
  });
}

class EstadoCreditoNotifier extends StateNotifier<EstadoCreditoState> {
  final ApiService _api;

  EstadoCreditoNotifier(this._api) : super(const EstadoCreditoState()) {
    cargar();
  }

  Future<void> cargar() async {
    state = const EstadoCreditoState(isLoading: true);
    try {
      final rawCreditos = await _api.getCreditos();
      if (!mounted) return;
      final creditosActivos = rawCreditos
          .map((c) => CreditoModel.fromJson(c as Map<String, dynamic>))
          .where((c) => c.estado == 'APROBADO' || c.estado == 'DESEMBOLSADO' || c.estado == 'ACTIVO')
          .toList();
      final solicitudes = rawCreditos
          .map((c) => SolicitudCreditoModel.fromJson(c as Map<String, dynamic>))
          .where((s) => s.estado == 'PENDIENTE' || s.estado == 'ENVIADO' || s.estado == 'RECHAZADO' || s.estado == 'EN_EVALUACION')
          .toList();

      CreditoModel? activeCredito = creditosActivos.isNotEmpty ? creditosActivos.first : null;

      CronogramaModel? cronograma;
      int pagadas = 0;
      int total = 0;
      if (activeCredito != null) {
        final cronoData = await _api.getCronograma(activeCredito.id);
        if (!mounted) return;
        if (cronoData.isNotEmpty) {
          cronograma = CronogramaModel.fromList(activeCredito.id, cronoData);
          total = cronograma.cuotas.length;
          pagadas = cronograma.cuotas.where((c) => c.pagada).length;
        }
      }

      state = EstadoCreditoState(
        creditosActivos: creditosActivos,
        solicitudes: solicitudes,
        cronogramaActual: cronograma,
        cuotasPagadas: pagadas,
        totalCuotas: total,
      );
    } catch (e) {
      if (!mounted) return;
      state = EstadoCreditoState(error: 'Error al cargar datos');
    }
  }
}

final estadoCreditoProvider =
    StateNotifierProvider<EstadoCreditoNotifier, EstadoCreditoState>((ref) {
  return EstadoCreditoNotifier(ApiService());
});
