import 'package:flutter/foundation.dart';

/// Configuración de URL base según la plataforma (Web detrás de Gateway vs Chrome dev vs Android).
///
/// Sobrescribible con:
/// `flutter run -d chrome --dart-define=API_BASE=http://localhost:8000`
/// `flutter run -d android --dart-define=API_BASE=http://10.0.2.2:8000`
/// O en Docker/Azure pasando `--build-arg API_BASE=""` para usar el mismo origen del Gateway.
class ApiConfig extends ChangeNotifier {
  ApiConfig() : _baseUrl = _defaultBaseUrl();

  static const String appVersion = '1.0.0+1';
  static const String _envBase = String.fromEnvironment('API_BASE');

  String _baseUrl;
  String get baseUrl => _baseUrl;

  String get plataformaEtiqueta {
    if (kIsWeb) return 'Web (Navegador)';
    if (defaultTargetPlatform == TargetPlatform.android) return 'Android';
    return defaultTargetPlatform.name;
  }

  static String _defaultBaseUrl() {
    if (_envBase.isNotEmpty) {
      return _normalizar(_envBase);
    }
    if (kIsWeb) {
      final origin = Uri.base;
      // Si la app web se sirve desde el Gateway (:8000) o Azure (:80/:443), usar mismo origen.
      if (origin.hasScheme &&
          (origin.scheme == 'http' || origin.scheme == 'https') &&
          (origin.port == 8000 || origin.port == 80 || origin.port == 443 || !origin.hasPort)) {
        return _normalizar(origin.origin);
      }
      return 'http://localhost:8000';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static String _normalizar(String url) {
    final trimmed = url.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  void updateBaseUrl(String nuevaUrl) {
    final limpia = _normalizar(nuevaUrl);
    if (limpia.isEmpty || limpia == _baseUrl) return;
    _baseUrl = limpia;
    notifyListeners();
  }

  void resetDefault() {
    _baseUrl = _defaultBaseUrl();
    notifyListeners();
  }
}
