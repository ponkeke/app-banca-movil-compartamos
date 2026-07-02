import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/simulador_credito.dart';
import '../../data/models/solicitud_model.dart';

class SolicitudState {
  final bool enviando;
  final SolicitudCreditoModel? creada;
  final String? error;
  final Map<String, dynamic>? evaluacion;

  const SolicitudState({this.enviando = false, this.creada, this.error, this.evaluacion});
}

class SolicitudNotifier extends StateNotifier<SolicitudState> {
  final ApiService _api;

  SolicitudNotifier(this._api) : super(const SolicitudState());

  Future<void> enviar({
    required double monto,
    required int plazoMeses,
    required double tasa,
    required String destino,
    required double ingresosDeclarados,
    String? nombreNegocio,
    String? rubroNegocio,
    double gastosMensuales = 0,
    int? antiguedadNegocioMeses,
    String? tipoNegocio,
    String garantia = 'sin_garantia',
    String tipoCuota = 'mensual',
    bool tieneReciboServicio = false,
    bool tieneDeclaracionIgv = false,
    bool tienePdt = false,
  }) async {
    state = const SolicitudState(enviando: true);

    try {
      final result = await _api.crearSolicitud(
        monto: monto,
        plazoMeses: plazoMeses,
        tasa: tasa,
        destino: destino,
        ingresosDeclarados: ingresosDeclarados,
        nombreNegocio: nombreNegocio,
        rubroNegocio: rubroNegocio,
        gastosMensuales: gastosMensuales,
        antiguedadNegocioMeses: antiguedadNegocioMeses,
        tipoNegocio: tipoNegocio,
        garantia: garantia,
        tipoCuota: tipoCuota,
        tieneReciboServicio: tieneReciboServicio,
        tieneDeclaracionIgv: tieneDeclaracionIgv,
        tienePdt: tienePdt,
      );

      if (result['id'] != null) {
        final solicitud = SolicitudCreditoModel(
          id: result['id'] as String,
          clienteId: '',
          monto: monto,
          plazoMeses: plazoMeses,
          tasa: tasa,
          cuota: SimuladorCredito(monto: monto, plazoMeses: plazoMeses, tea: tasa).cuotaMensual,
          destino: destino,
          ingresos: ingresosDeclarados,
          nombreNegocio: nombreNegocio,
          rubroNegocio: rubroNegocio,
          estado: 'PENDIENTE',
        );
        state = SolicitudState(creada: solicitud, evaluacion: result['score'] != null ? {'puntaje': result['score']} : null);
      } else {
        state = SolicitudState(error: 'Error al crear solicitud');
      }
    } catch (e) {
      state = SolicitudState(error: 'Error de conexión. Intente nuevamente.');
    }
  }
}

final solicitudFormProvider = StateNotifierProvider<SolicitudNotifier, SolicitudState>((ref) {
  return SolicitudNotifier(ApiService());
});
