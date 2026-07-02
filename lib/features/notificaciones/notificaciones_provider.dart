import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';
import '../../data/models/notificacion_model.dart';
import '../dashboard/dashboard_provider.dart';

class NotificacionesState {
  final bool isLoading;
  final List<NotificacionModel> notificaciones;
  final String? error;

  int get noLeidas =>
      notificaciones.where((n) => !n.leida).length;

  const NotificacionesState({
    this.isLoading = false,
    this.notificaciones = const [],
    this.error,
  });
}

class NotificacionesNotifier extends StateNotifier<NotificacionesState> {
  final ApiService _api;
  final Ref _ref;

  NotificacionesNotifier(this._api, this._ref) : super(const NotificacionesState()) {
    cargar();
  }

  Future<void> cargar() async {
    state = const NotificacionesState(isLoading: true);
    try {
      final data = await _api.getNotificaciones();
      if (!mounted) return;
      final notificaciones = data
          .map((d) => NotificacionModel.fromJson(d as Map<String, dynamic>))
          .toList();
      state = NotificacionesState(notificaciones: notificaciones);
    } catch (e) {
      if (!mounted) return;
      state = NotificacionesState(error: 'Error al cargar notificaciones');
    }
  }

  Future<void> marcarComoLeida(String notifId) async {
    try {
      await _api.marcarNotificacionLeida(notifId);
      if (!mounted) return;
      final updated = state.notificaciones.map((n) {
        if (n.id == notifId) {
          return NotificacionModel(
            id: n.id,
            clienteId: n.clienteId,
            tipo: n.tipo,
            titulo: n.titulo,
            mensaje: n.mensaje,
            leida: true,
            createdAt: n.createdAt,
          );
        }
        return n;
      }).toList();
      state = NotificacionesState(notificaciones: updated);
      _ref.invalidate(dashboardProvider);
    } catch (_) {}
  }

  Future<void> marcarTodasLeidas() async {
    for (final n in state.notificaciones.where((n) => !n.leida)) {
      try {
        await _api.marcarNotificacionLeida(n.id);
      } catch (_) {}
    }
    if (!mounted) return;
    final updated = state.notificaciones
        .map((n) => n.leida
            ? n
            : NotificacionModel(
                id: n.id,
                clienteId: n.clienteId,
                tipo: n.tipo,
                titulo: n.titulo,
                mensaje: n.mensaje,
                leida: true,
                createdAt: n.createdAt,
              ))
        .toList();
    state = NotificacionesState(notificaciones: updated);
    _ref.invalidate(dashboardProvider);
  }
}

final notificacionesProvider =
    StateNotifierProvider<NotificacionesNotifier, NotificacionesState>((ref) {
  return NotificacionesNotifier(ApiService(), ref);
});
