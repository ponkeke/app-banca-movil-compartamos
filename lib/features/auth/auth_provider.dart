import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';
import '../../data/models/cliente_model.dart';
import '../cuentas/cuentas_provider.dart';
import '../dashboard/dashboard_provider.dart';
import '../notificaciones/notificaciones_provider.dart';
import '../estado_credito/estado_credito_provider.dart';

class AuthState {
  final bool isLoading;
  final bool isLoggedIn;
  final String? error;
  final ClienteModel? cliente;

  const AuthState({
    this.isLoading = false,
    this.isLoggedIn = false,
    this.error,
    this.cliente,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? error,
    ClienteModel? cliente,
  }) => AuthState(
    isLoading: isLoading ?? this.isLoading,
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    error: error,
    cliente: cliente ?? this.cliente,
  );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _api;
  final Ref _ref;

  AuthNotifier(this._api, this._ref) : super(const AuthState(isLoading: true)) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    if (_api.isLoggedIn) {
      try {
        final data = await _api.getPerfil().timeout(const Duration(seconds: 5));
        final cliente = ClienteModel.fromJson(data);
        state = AuthState(isLoggedIn: true, cliente: cliente);
        return;
      } catch (_) {}
    }
    state = const AuthState();
  }

  Future<void> login(String dni, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.login(dni, password);
      final clienteData = data['cliente'] as Map<String, dynamic>?;
      final cliente = clienteData != null ? ClienteModel.fromJson(clienteData) : null;
      _ref.invalidate(cuentasProvider);
      _ref.invalidate(dashboardProvider);
      _ref.invalidate(notificacionesProvider);
      _ref.invalidate(estadoCreditoProvider);
      state = AuthState(isLoggedIn: true, cliente: cliente);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error de conexión');
    }
  }

  Future<void> register(String dni, String password, Map<String, dynamic> datosCliente) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _api.register(
        dni: dni,
        password: password,
        nombres: datosCliente['nombres'] ?? '',
        apellidos: datosCliente['apellidos'] ?? '',
        email: datosCliente['email'],
        telefono: datosCliente['telefono'],
        direccion: datosCliente['direccion'],
      );
      final data = await _api.getPerfil();
      final cliente = ClienteModel.fromJson(data);
      _ref.invalidate(cuentasProvider);
      _ref.invalidate(dashboardProvider);
      _ref.invalidate(notificacionesProvider);
      _ref.invalidate(estadoCreditoProvider);
      state = AuthState(isLoggedIn: true, cliente: cliente);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error de conexión');
    }
  }

  void forceNotLoggedIn() {
    if (!mounted) return;
    state = const AuthState();
  }

  Future<void> logout() async {
    await _api.logout();
    state = const AuthState();
    _ref.invalidate(cuentasProvider);
    _ref.invalidate(dashboardProvider);
    _ref.invalidate(notificacionesProvider);
    _ref.invalidate(estadoCreditoProvider);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ApiService(), ref);
});
