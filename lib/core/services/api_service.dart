import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String _baseUrlKey = 'api_base_url';
  static const String _tokenKey = 'api_token';
  static const String _defaultBaseUrl = 'http://192.168.1.45:8010';
  static const Duration _timeout = Duration(seconds: 60);

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  http.Client _client = http.Client();
  final _storage = const FlutterSecureStorage();
  String? _token;
  String _baseUrl = _defaultBaseUrl;

  String get baseUrl => _baseUrl;

  Future<void> init() async {
    _token = await _storage.read(key: _tokenKey);
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      _baseUrl = fromEnv;
    } else {
      _baseUrl = await _storage.read(key: _baseUrlKey) ?? _defaultBaseUrl;
    }
  }

  Future<void> setBaseUrl(String url) async {
    _baseUrl = url;
    await _storage.write(key: _baseUrlKey, value: url);
  }

  bool get isLoggedIn => _token != null;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<void> _saveToken(String token) async {
    _token = token;
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<void> clearToken() async {
    _token = null;
    await _storage.delete(key: _tokenKey);
  }

  Future<Map<String, dynamic>> login(String dni, String password) async {
    final resp = await _request(() => _client.post(
      Uri.parse('$_baseUrl/cliente/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numero_documento': dni, 'password': password}),
    ));
    if (resp.statusCode != 200) {
      final err = _tryParseError(resp);
      throw ApiException(resp.statusCode, err ?? 'Credenciales inválidas');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    await _saveToken(data['access_token'] as String);
    return data;
  }

  Future<Map<String, dynamic>> register({
    required String dni,
    required String password,
    required String nombres,
    required String apellidos,
    String? email,
    String? telefono,
    String? direccion,
  }) async {
    final resp = await _request(() => _client.post(
      Uri.parse('$_baseUrl/cliente/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'numero_documento': dni,
        'password': password,
        'nombres': nombres,
        'apellidos': apellidos,
        if (email != null) 'email': email,
        if (telefono != null) 'telefono': telefono,
        if (direccion != null) 'direccion': direccion,
      }),
    ));
    if (resp.statusCode != 200) {
      final err = _tryParseError(resp);
      throw ApiException(resp.statusCode, err ?? 'Error al registrar');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    await _saveToken(data['access_token'] as String);
    return data;
  }

  Future<void> logout() async {
    await clearToken();
  }

  Future<Map<String, dynamic>> getPerfil() async {
    return _get('/cliente/perfil');
  }

  Future<List<dynamic>> getCuentas() async {
    return _getList('/cliente/cuentas');
  }

  Future<List<dynamic>> getCreditos() async {
    return _getList('/cliente/creditos');
  }

  Future<List<dynamic>> getCronograma(String creditoId) async {
    return _getList('/cliente/creditos/$creditoId/cronograma');
  }

  Future<List<dynamic>> getMovimientos({int limit = 20}) async {
    return _getList('/cliente/movimientos?limit=$limit');
  }

  Future<List<dynamic>> getMovimientosPorCuenta(String codCuenta, {int limit = 20}) async {
    return _getList('/cliente/movimientos?limit=$limit&cuenta=$codCuenta');
  }

  Future<List<dynamic>> getTarjetas() async {
    return _getList('/cliente/tarjetas');
  }

  Future<List<dynamic>> getNotificaciones() async {
    return _getList('/cliente/notificaciones');
  }

  Future<void> marcarNotificacionLeida(String id) async {
    await _put('/cliente/notificaciones/$id/leer');
  }

  Future<Map<String, dynamic>> crearSolicitud({
    required double monto,
    required int plazoMeses,
    required double tasa,
    required String destino,
    double? ingresosDeclarados,
    String? ruc,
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
    return _post('/cliente/solicitudes', {
      'monto_solicitado': monto,
      'plazo': plazoMeses,
      'tea': tasa,
      'destino': destino,
      'ingresos_declarados': ingresosDeclarados,
      'ruc': ruc,
      'nombre_negocio': nombreNegocio,
      'rubro_negocio': rubroNegocio,
      'gastos_mensuales': gastosMensuales,
      'antiguedad_negocio_meses': antiguedadNegocioMeses,
      'tipo_negocio': tipoNegocio,
      'garantia': garantia,
      'tipo_cuota': tipoCuota,
      'tiene_recibo_servicio': tieneReciboServicio,
      'tiene_declaracion_igv': tieneDeclaracionIgv,
      'tiene_pdt': tienePdt,
    });
  }

  Future<Map<String, dynamic>> crearOperacion({
    required String tipo,
    required double monto,
    String? cuentaOrigen,
    String? cuentaDestino,
    String moneda = 'PEN',
  }) async {
    return _post('/cliente/operaciones', {
      'tipo': tipo,
      'monto': monto,
      'cod_cuenta_origen': cuentaOrigen,
      'cod_cuenta_destino': cuentaDestino,
      'moneda': moneda,
    });
  }

  // ── Nuevos métodos ──

  Future<List<dynamic>> buscarDestinatario(String query) async {
    final encoded = Uri.encodeQueryComponent(query);
    return _getList('/cliente/buscar-destinatario?q=$encoded');
  }

  Future<Map<String, dynamic>> transferir({
    required String cuentaOrigenId,
    required String cuentaDestinoCod,
    required double monto,
    String descripcion = '',
    String destinatarioNombre = '',
  }) async {
    return _post('/cliente/transferir', {
      'cuenta_origen_id': cuentaOrigenId,
      'cuenta_destino_cod': cuentaDestinoCod,
      'monto': monto,
      'descripcion': descripcion,
      'destinatario_nombre': destinatarioNombre,
    });
  }

  Future<Map<String, dynamic>> yape({
    required String cuentaOrigenId,
    required String telefonoDestino,
    required double monto,
    String descripcion = '',
  }) async {
    return _post('/cliente/yape', {
      'cuenta_origen_id': cuentaOrigenId,
      'telefono_destino': telefonoDestino,
      'monto': monto,
      'descripcion': descripcion,
    });
  }

  Future<Map<String, dynamic>> pagarCuota({
    required String cuentaOrigenId,
    required String creditoId,
    required String cuotaId,
  }) async {
    return _post('/cliente/pagar-cuota', {
      'cuenta_origen_id': cuentaOrigenId,
      'credito_id': creditoId,
      'cuota_id': cuotaId,
    });
  }

  Future<Map<String, dynamic>> recargarCelular({
    required String cuentaOrigenId,
    required String operador,
    required String telefono,
    required double monto,
  }) async {
    return _post('/cliente/recargar', {
      'cuenta_origen_id': cuentaOrigenId,
      'operador': operador,
      'telefono': telefono,
      'monto': monto,
    });
  }

  Future<Map<String, dynamic>> pagarServicio({
    required String cuentaOrigenId,
    required String servicio,
    required String codigoServicio,
    required double monto,
  }) async {
    return _post('/cliente/pagar-servicio', {
      'cuenta_origen_id': cuentaOrigenId,
      'servicio': servicio,
      'codigo_servicio': codigoServicio,
      'monto': monto,
    });
  }

  Future<List<dynamic>> getComprobantes({int limit = 20}) async {
    return _getList('/cliente/comprobantes?limit=$limit');
  }

  Future<Map<String, dynamic>> getComprobante(String operacionId) async {
    return _get('/cliente/comprobantes/$operacionId');
  }

  // --- Internal HTTP helpers ---

  Future<http.Response> _request(Future<http.Response> Function() fn) async {
    try {
      return await fn().timeout(_timeout);
    } on SocketException {
      _client = http.Client();
      try {
        return await fn().timeout(_timeout);
      } catch (_) {
        throw ApiException(0, 'Error de conexión');
      }
    } on HttpException {
      _client = http.Client();
      try {
        return await fn().timeout(_timeout);
      } catch (_) {
        throw ApiException(0, 'Error de conexión');
      }
    } on http.ClientException {
      _client = http.Client();
      try {
        return await fn().timeout(_timeout);
      } catch (_) {
        throw ApiException(0, 'Error de conexión');
      }
    }
  }

  Future<Map<String, dynamic>> _get(String path) async {
    final resp = await _request(() => _client.get(Uri.parse('$_baseUrl$path'), headers: _headers));
    if (resp.statusCode != 200) throw ApiException(resp.statusCode, _tryParseError(resp) ?? 'Error');
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<List<dynamic>> _getList(String path) async {
    final resp = await _request(() => _client.get(Uri.parse('$_baseUrl$path'), headers: _headers));
    if (resp.statusCode != 200) throw ApiException(resp.statusCode, _tryParseError(resp) ?? 'Error');
    return jsonDecode(resp.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final resp = await _request(() => _client.post(
      Uri.parse('$_baseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    ));
    if (resp.statusCode != 200) throw ApiException(resp.statusCode, _tryParseError(resp) ?? 'Error');
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  Future<void> _put(String path) async {
    final resp = await _request(() => _client.put(Uri.parse('$_baseUrl$path'), headers: _headers));
    if (resp.statusCode != 200) throw ApiException(resp.statusCode, _tryParseError(resp) ?? 'Error');
  }

  String? _tryParseError(http.Response resp) {
    try {
      final body = jsonDecode(resp.body);
      if (body is Map) return body['detail'] as String?;
    } catch (_) {}
    return null;
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);
  @override
  String toString() => message;
}
