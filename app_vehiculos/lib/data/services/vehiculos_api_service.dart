import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_mensaje.dart';
import '../models/cotizacion.dart';
import '../models/recomendacion.dart';
import '../models/usuario.dart';
import '../models/vehiculo.dart';
import 'api_config.dart';

class ApiException implements Exception {
  const ApiException(this.mensaje, {this.statusCode});

  final String mensaje;
  final int? statusCode;

  @override
  String toString() => mensaje;
}

/// Cliente HTTP desacoplado que consume exclusivamente la API REST JSON de vehículos.
class VehiculosApiService {
  VehiculosApiService({
    required ApiConfig config,
    http.Client? client,
  })  : _config = config,
        _client = client ?? http.Client();

  final ApiConfig _config;
  final http.Client _client;
  static const Duration _timeout = Duration(seconds: 8);

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('${_config.baseUrl}/api/vehiculos$path');
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers({String? token, String? idempotencyKey}) {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (idempotencyKey != null && idempotencyKey.isNotEmpty) {
      headers['Idempotency-Key'] = idempotencyKey;
    }
    return headers;
  }

  Map<String, dynamic> _decodificarMapa(http.Response response) {
    if (response.body.isEmpty) {
      return const {};
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw ApiException(
      'Respuesta inesperada del servidor (HTTP ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }

  Never _lanzarError(http.Response response) {
    String detalle = 'Error del servidor (HTTP ${response.statusCode}).';
    try {
      final mapa = _decodificarMapa(response);
      if (mapa['error'] is String && (mapa['error'] as String).isNotEmpty) {
        detalle = mapa['error'] as String;
      }
    } catch (_) {
      // Mantener mensaje genérico si el cuerpo no es JSON.
    }
    throw ApiException(detalle, statusCode: response.statusCode);
  }

  Future<http.Response> _ejecutar(Future<http.Response> Function() peticion) async {
    try {
      return await peticion().timeout(_timeout);
    } on TimeoutException {
      throw ApiException(
        'Tiempo de espera agotado al conectar con ${_config.baseUrl}. Verifica que el backend esté activo.',
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(
        'No se pudo conectar con ${_config.baseUrl}. Inicia el servidor Django o revisa la URL base.',
      );
    }
  }

  Future<SaludApi> verificarSalud() async {
    final res = await _ejecutar(
      () => _client.get(_uri('/salud/'), headers: _headers()),
    );
    if (res.statusCode == 200) {
      return SaludApi.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<SesionAuth> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async {
    final res = await _ejecutar(
      () => _client.post(
        _uri('/auth/registro/'),
        headers: _headers(),
        body: jsonEncode({
          'username': username,
          'nombre': nombre,
          'email': email,
          'password': password,
        }),
      ),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return SesionAuth.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<SesionAuth> login({
    required String username,
    required String password,
  }) async {
    final res = await _ejecutar(
      () => _client.post(
        _uri('/auth/login/'),
        headers: _headers(),
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ),
    );
    if (res.statusCode == 200) {
      return SesionAuth.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<List<Vehiculo>> obtenerCatalogo({
    String? query,
    String? marca,
    String? tipo,
    bool soloPopulares = false,
    bool soloDestacados = false,
  }) async {
    final params = <String, String>{};
    if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();
    if (marca != null && marca.trim().isNotEmpty) params['marca'] = marca.trim();
    if (tipo != null && tipo.trim().isNotEmpty) params['tipo'] = tipo.trim();
    if (soloPopulares) params['popular'] = '1';
    if (soloDestacados) params['destacado'] = '1';

    final res = await _ejecutar(
      () => _client.get(_uri('/catalogo/', params), headers: _headers()),
    );
    if (res.statusCode == 200) {
      final mapa = _decodificarMapa(res);
      final lista = (mapa['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      return lista.map(Vehiculo.fromJson).toList();
    }
    _lanzarError(res);
  }

  Future<Vehiculo> obtenerDetalleVehiculo(String codigo) async {
    final limpio = Uri.encodeComponent(codigo.trim());
    final res = await _ejecutar(
      () => _client.get(_uri('/catalogo/$limpio/'), headers: _headers()),
    );
    if (res.statusCode == 200) {
      return Vehiculo.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<RecomendacionVehiculoResultado> recomendar(
    VehiculoConsultaInput entrada,
  ) async {
    final res = await _ejecutar(
      () => _client.post(
        _uri('/recomendar/'),
        headers: _headers(),
        body: jsonEncode(entrada.toJson()),
      ),
    );
    if (res.statusCode == 200) {
      return RecomendacionVehiculoResultado.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<ChatRespuesta> enviarMensajeAsistente({
    required String mensaje,
    required Map<String, dynamic> contexto,
  }) async {
    final res = await _ejecutar(
      () => _client.post(
        _uri('/asistente/'),
        headers: _headers(),
        body: jsonEncode({
          'mensaje': mensaje,
          'contexto': contexto,
        }),
      ),
    );
    if (res.statusCode == 200) {
      return ChatRespuesta.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<CotizacionSolicitud> crearCotizacion({
    required VehiculoConsultaInput entrada,
    required String clienteContacto,
    String? vehiculoCodigo,
    String? token,
    String? idempotencyKey,
  }) async {
    final clave = idempotencyKey ??
        'web-${DateTime.now().microsecondsSinceEpoch}-${clienteContacto.hashCode}';
    final res = await _ejecutar(
      () => _client.post(
        _uri('/solicitudes/'),
        headers: _headers(token: token, idempotencyKey: clave),
        body: jsonEncode(
          entrada.toJson(
            clienteContacto: clienteContacto,
            vehiculoCodigo: vehiculoCodigo,
          ),
        ),
      ),
    );
    if (res.statusCode == 201 || res.statusCode == 200) {
      return CotizacionSolicitud.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<CotizacionSolicitud> consultarFolio(String folio) async {
    final limpio = Uri.encodeComponent(folio.trim().toUpperCase());
    final res = await _ejecutar(
      () => _client.get(_uri('/solicitudes/$limpio/'), headers: _headers()),
    );
    if (res.statusCode == 200) {
      return CotizacionSolicitud.fromJson(_decodificarMapa(res));
    }
    _lanzarError(res);
  }

  Future<List<CotizacionSolicitud>> listarSolicitudes({String? token}) async {
    final res = await _ejecutar(
      () => _client.get(
        _uri('/solicitudes/'),
        headers: _headers(token: token),
      ),
    );
    if (res.statusCode == 200) {
      final mapa = _decodificarMapa(res);
      final lista = (mapa['items'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
      return lista.map(CotizacionSolicitud.fromJson).toList();
    }
    _lanzarError(res);
  }
}
