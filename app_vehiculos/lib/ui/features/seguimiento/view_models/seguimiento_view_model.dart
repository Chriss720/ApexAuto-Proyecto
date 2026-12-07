import 'package:app_vehiculos/data/models/cotizacion.dart';
import 'package:app_vehiculos/data/repositories/vehiculos_repository.dart';
import 'package:flutter/foundation.dart';

class SeguimientoViewModel extends ChangeNotifier {
  SeguimientoViewModel({required VehiculosRepository repository})
      : _repository = repository;

  final VehiculosRepository _repository;

  List<CotizacionSolicitud> _recientes = const [];
  List<CotizacionSolicitud> get recientes => _recientes;

  CotizacionSolicitud? _encontrada;
  CotizacionSolicitud? get encontrada => _encontrada;

  bool _cargandoLista = false;
  bool get cargandoLista => _cargandoLista;

  bool _buscando = false;
  bool get buscando => _buscando;

  String? _errorLista;
  String? get errorLista => _errorLista;

  String? _errorBusqueda;
  String? get errorBusqueda => _errorBusqueda;

  Future<void> cargarRecientes() async {
    _cargandoLista = true;
    _errorLista = null;
    notifyListeners();
    try {
      _recientes = await _repository.listarCotizaciones();
    } catch (e) {
      _errorLista = e.toString();
    } finally {
      _cargandoLista = false;
      notifyListeners();
    }
  }

  Future<void> buscarFolio(String folio) async {
    final limpio = folio.trim().toUpperCase();
    if (limpio.isEmpty) {
      _errorBusqueda = 'Ingresa un folio (ej. VEH-2026-A1B2C3).';
      notifyListeners();
      return;
    }
    _buscando = true;
    _errorBusqueda = null;
    notifyListeners();
    try {
      _encontrada = await _repository.consultarFolio(limpio);
    } catch (e) {
      _encontrada = null;
      _errorBusqueda = e.toString();
    } finally {
      _buscando = false;
      notifyListeners();
    }
  }

  void seleccionarCotizacion(CotizacionSolicitud s) {
    _encontrada = s;
    _errorBusqueda = null;
    notifyListeners();
  }
}
