import 'package:app_vehiculos/data/models/cotizacion.dart';
import 'package:app_vehiculos/data/models/recomendacion.dart';
import 'package:app_vehiculos/data/models/vehiculo.dart';
import 'package:app_vehiculos/data/repositories/vehiculos_repository.dart';
import 'package:flutter/foundation.dart';

class RecomendadorViewModel extends ChangeNotifier {
  RecomendadorViewModel({required VehiculosRepository repository})
      : _repository = repository;

  final VehiculosRepository _repository;

  int _pasajeros = 5;
  int get pasajeros => _pasajeros;

  String _usoPrincipal = 'escuela';
  String get usoPrincipal => _usoPrincipal;

  String _combustible = 'indiferente';
  String get combustible => _combustible;

  String _terreno = 'ciudad';
  String get terreno => _terreno;

  String _prioridad = 'ahorro';
  String get prioridad => _prioridad;

  String? _vehiculoCodigoSeleccionado;
  String? get vehiculoCodigoSeleccionado => _vehiculoCodigoSeleccionado;

  bool _evaluando = false;
  bool get evaluando => _evaluando;

  bool _registrando = false;
  bool get registrando => _registrando;

  String? _error;
  String? get error => _error;

  RecomendacionVehiculoResultado? _recomendacion;
  RecomendacionVehiculoResultado? get recomendacion => _recomendacion;

  CotizacionSolicitud? _ultimaCotizacion;
  CotizacionSolicitud? get ultimaCotizacion => _ultimaCotizacion;

  void preseleccionarVehiculo(Vehiculo v) {
    _vehiculoCodigoSeleccionado = v.codigo;
    _pasajeros = v.pasajeros.clamp(2, 7);
    if (v.combustible.toLowerCase().contains('eléctrico')) {
      _combustible = 'electrico';
    } else if (v.combustible.toLowerCase().contains('híbrido')) {
      _combustible = 'hibrido';
    } else {
      _combustible = 'gasolina';
    }
    if (v.segmentoClave == 'pickup_trabajo') {
      _usoPrincipal = 'carga';
      _terreno = 'terraceria';
    } else if (v.segmentoClave == 'suv_familiar') {
      _usoPrincipal = 'familia';
      _terreno = 'mixto';
    } else if (v.segmentoClave == 'compacto_urbano') {
      _usoPrincipal = 'escuela';
      _terreno = 'ciudad';
    }
    _recomendacion = null;
    _ultimaCotizacion = null;
    _error = null;
    notifyListeners();
  }

  void cargarCasoRegla() {
    _vehiculoCodigoSeleccionado = null;
    _pasajeros = 5;
    _usoPrincipal = 'carga';
    _combustible = 'gasolina';
    _terreno = 'terraceria';
    _prioridad = 'potencia';
    _recomendacion = null;
    _ultimaCotizacion = null;
    _error = null;
    notifyListeners();
  }

  void setPasajeros(int v) {
    _pasajeros = v;
    notifyListeners();
  }

  void setUsoPrincipal(String v) {
    _usoPrincipal = v;
    notifyListeners();
  }

  void setCombustible(String v) {
    _combustible = v;
    notifyListeners();
  }

  void setTerreno(String v) {
    _terreno = v;
    notifyListeners();
  }

  void setPrioridad(String v) {
    _prioridad = v;
    notifyListeners();
  }

  VehiculoConsultaInput construirEntrada(int presupuestoMxn) {
    return VehiculoConsultaInput(
      presupuestoMxn: presupuestoMxn,
      pasajeros: _pasajeros,
      usoPrincipal: _usoPrincipal,
      combustiblePreferido: _combustible,
      terreno: _terreno,
      prioridad: _prioridad,
    );
  }

  Future<bool> evaluar({required int presupuestoMxn}) async {
    _evaluando = true;
    _error = null;
    _ultimaCotizacion = null;
    notifyListeners();
    try {
      _recomendacion = await _repository.obtenerRecomendacion(
        construirEntrada(presupuestoMxn),
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _evaluando = false;
      notifyListeners();
    }
  }

  Future<CotizacionSolicitud?> confirmarCotizacion({
    required int presupuestoMxn,
    required String clienteContacto,
    String? vehiculoCodigo,
  }) async {
    _registrando = true;
    _error = null;
    notifyListeners();
    try {
      final creada = await _repository.registrarCotizacion(
        entrada: construirEntrada(presupuestoMxn),
        clienteContacto: clienteContacto,
        vehiculoCodigo: vehiculoCodigo ?? _vehiculoCodigoSeleccionado,
      );
      _ultimaCotizacion = creada;
      return creada;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _registrando = false;
      notifyListeners();
    }
  }
}
