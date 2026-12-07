import 'package:app_vehiculos/data/models/vehiculo.dart';
import 'package:app_vehiculos/data/repositories/vehiculos_repository.dart';
import 'package:flutter/foundation.dart';

class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel({required VehiculosRepository repository})
      : _repository = repository;

  final VehiculosRepository _repository;

  List<Vehiculo> _items = const [];
  List<Vehiculo> get items => _items;

  bool _cargando = false;
  bool get cargando => _cargando;

  String? _error;
  String? get error => _error;

  String _busqueda = '';
  String get busqueda => _busqueda;

  String? _marcaFiltro;
  String? get marcaFiltro => _marcaFiltro;

  String? _tipoFiltro;
  String? get tipoFiltro => _tipoFiltro;

  // 'popular' | 'destacado' | 'todos'
  String _tabCatalogo = 'popular';
  String get tabCatalogo => _tabCatalogo;

  Vehiculo? get heroVehiculo {
    for (final v in _items) {
      if (v.codigo == 'tesla_roadster') return v;
    }
    return _items.isNotEmpty ? _items.first : null;
  }

  Future<void> cargar({
    String? busqueda,
    String? marca,
    String? tipo,
    String? tab,
    bool limpiarMarca = false,
    bool limpiarTipo = false,
  }) async {
    if (busqueda != null) _busqueda = busqueda;
    if (limpiarMarca) {
      _marcaFiltro = null;
    } else if (marca != null) {
      _marcaFiltro = marca;
    }
    if (limpiarTipo) {
      _tipoFiltro = null;
    } else if (tipo != null) {
      _tipoFiltro = tipo;
    }
    if (tab != null) _tabCatalogo = tab;

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final hayFiltroEspecifico =
          _busqueda.trim().isNotEmpty || _marcaFiltro != null || _tipoFiltro != null;
      _items = await _repository.obtenerCatalogo(
        query: _busqueda,
        marca: _marcaFiltro,
        tipo: _tipoFiltro,
        soloPopulares: !hayFiltroEspecifico && _tabCatalogo == 'popular',
        soloDestacados: !hayFiltroEspecifico && _tabCatalogo == 'destacado',
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void limpiarFiltros() {
    _busqueda = '';
    _marcaFiltro = null;
    _tipoFiltro = null;
    _tabCatalogo = 'todos';
    cargar();
  }
}
