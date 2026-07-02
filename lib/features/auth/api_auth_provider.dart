import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/api_service.dart';
import '../../data/models/cliente_model.dart';

class ApiAuthState {
  final bool isLoading;
  final bool isLoggedIn;
  final String? error;
  final ClienteModel? cliente;

  const ApiAuthState({
    this.isLoading = false,
    this.isLoggedIn = false,
    this.error,
    this.cliente,
  });

  ApiAuthState copyWith({
    bool? isLoading,
    bool? isLoggedIn,
    String? error,
    ClienteModel? cliente,
  }) => ApiAuthState(
    isLoading: isLoading ?? this.isLoading,
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    error: error,
    cliente: cliente ?? this.cliente,
  );
}

class ApiAuthNotifier extends StateNotifier<ApiAuthState> {
  final ApiService _api;

  ApiAuthNotifier(this._api) : super(const ApiAuthState(isLoading: true)) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    if (_api.isLoggedIn) {
      try {
        final data = await _api.getPerfil();
        final cliente = ClienteModel.fromJson(data);
        state = ApiAuthState(isLoggedIn: true, cliente: cliente);
      } catch (_) {
        state = const ApiAuthState();
      }
    } else {
      state = const ApiAuthState();
    }
  }

  Future<void> login(String dni, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.login(dni, password);
      final clienteData = data['cliente'] as Map<String, dynamic>?;
      final cliente = clienteData != null ? ClienteModel.fromJson(clienteData) : null;
      state = ApiAuthState(isLoggedIn: true, cliente: cliente);
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error de conexión');
    }
  }

  Future<bool> register({
    required String dni,
    required String password,
    required String nombres,
    required String apellidos,
    String? email,
    String? telefono,
    String? direccion,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _api.register(
        dni: dni,
        password: password,
        nombres: nombres,
        apellidos: apellidos,
        email: email,
        telefono: telefono,
        direccion: direccion,
      );
      final clienteData = data['cliente'] as Map<String, dynamic>?;
      final cliente = clienteData != null ? ClienteModel.fromJson(clienteData) : null;
      state = ApiAuthState(isLoggedIn: true, cliente: cliente);
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'Error de conexión');
      return false;
    }
  }

  Future<void> logout() async {
    await _api.logout();
    state = const ApiAuthState();
  }
}

final apiAuthProvider = StateNotifierProvider<ApiAuthNotifier, ApiAuthState>((ref) {
  return ApiAuthNotifier(ApiService());
});
