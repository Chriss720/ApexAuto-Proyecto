import 'package:app_vehiculos/data/models/usuario.dart';
import 'package:app_vehiculos/data/repositories/vehiculos_repository.dart';
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required VehiculosRepository repository})
      : _repository = repository;

  final VehiculosRepository _repository;

  bool _cargando = false;
  bool get cargando => _cargando;

  bool _verificandoSalud = false;
  bool get verificandoSalud => _verificandoSalud;

  String? _error;
  String? get error => _error;

  SaludApi? _salud;
  SaludApi? get salud => _salud;

  Usuario? get usuario => _repository.sesion?.usuario;
  bool get autenticado => _repository.sesion != null;

  Future<void> comprobarSalud() async {
    _verificandoSalud = true;
    notifyListeners();
    try {
      _salud = await _repository.verificarSalud();
    } catch (_) {
      _salud = null;
    } finally {
      _verificandoSalud = false;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.iniciarSesion(username: username, password: password);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> registrar({
    required String username,
    required String nombre,
    required String email,
    required String password,
  }) async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      await _repository.registrarUsuario(
        username: username,
        nombre: nombre,
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  void cerrarSesion() {
    _repository.cerrarSesion();
    _error = null;
    notifyListeners();
  }
}
