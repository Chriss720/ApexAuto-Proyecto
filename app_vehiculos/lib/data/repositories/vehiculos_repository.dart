import '../models/chat_mensaje.dart';
import '../models/cotizacion.dart';
import '../models/recomendacion.dart';
import '../models/usuario.dart';
import '../models/vehiculo.dart';
import '../services/vehiculos_api_service.dart';

/// Patrón Repository: centraliza el acceso a catálogo, recomendador, asistente, folios y auth.
class VehiculosRepository {
  VehiculosRepository({required VehiculosApiService apiService})
      : _api = apiService;

  final VehiculosApiService _api;
  SesionAuth? _sesion;

  SesionAuth? get sesion => _sesion;
  String? get token => _sesion?.token;

  Future<SaludApi> verificarSalud() => _api.verificarSalud();

  Future<SesionAuth> iniciarSesion({
    required String username,
    required String password,
  }) async {
    final sesion = await _api.login(username: username, password: password);
    _sesion = sesion;
    return sesion;
  }

  Future<SesionAuth> registrarUsuario({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async {
    final sesion = await _api.registrar(
      username: username,
      nombre: nombre,
      email: email,
      password: password,
    );
    _sesion = sesion;
    return sesion;
  }

  void cerrarSesion() {
    _sesion = null;
  }

  Future<List<Vehiculo>> obtenerCatalogo({
    String? query,
    String? marca,
    String? tipo,
    bool soloPopulares = false,
    bool soloDestacados = false,
  }) {
    return _api.obtenerCatalogo(
      query: query,
      marca: marca,
      tipo: tipo,
      soloPopulares: soloPopulares,
      soloDestacados: soloDestacados,
    );
  }

  Future<Vehiculo> obtenerDetalleVehiculo(String codigo) {
    return _api.obtenerDetalleVehiculo(codigo);
  }

  Future<RecomendacionVehiculoResultado> obtenerRecomendacion(
    VehiculoConsultaInput entrada,
  ) {
    return _api.recomendar(entrada);
  }

  Future<ChatRespuesta> enviarMensajeAsistente({
    required String mensaje,
    required Map<String, dynamic> contexto,
  }) {
    return _api.enviarMensajeAsistente(
      mensaje: mensaje,
      contexto: contexto,
    );
  }

  Future<CotizacionSolicitud> registrarCotizacion({
    required VehiculoConsultaInput entrada,
    required String clienteContacto,
    String? vehiculoCodigo,
  }) {
    return _api.crearCotizacion(
      entrada: entrada,
      clienteContacto: clienteContacto,
      vehiculoCodigo: vehiculoCodigo,
      token: _sesion?.token,
    );
  }

  Future<CotizacionSolicitud> consultarFolio(String folio) {
    return _api.consultarFolio(folio);
  }

  Future<List<CotizacionSolicitud>> listarCotizaciones() {
    return _api.listarSolicitudes(token: _sesion?.token);
  }
}
