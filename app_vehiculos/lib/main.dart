import 'package:flutter/material.dart';

import 'data/repositories/vehiculos_repository.dart';
import 'data/services/api_config.dart';
import 'data/services/vehiculos_api_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/catalogo/view_models/catalogo_view_model.dart';
import 'ui/features/chatbot/view_models/chatbot_view_model.dart';
import 'ui/features/recomendador/view_models/recomendador_view_model.dart';
import 'ui/features/seguimiento/view_models/seguimiento_view_model.dart';
import 'ui/features/shell/home_shell.dart';

void main() {
  runApp(const ApexAutoApp());
}

class ApexAutoApp extends StatefulWidget {
  const ApexAutoApp({super.key});

  @override
  State<ApexAutoApp> createState() => _ApexAutoAppState();
}

class _ApexAutoAppState extends State<ApexAutoApp> {
  late final ApiConfig _apiConfig;
  late final VehiculosRepository _repository;
  late final AuthViewModel _authViewModel;
  late final CatalogoViewModel _catalogoViewModel;
  late final ChatbotViewModel _chatbotViewModel;
  late final RecomendadorViewModel _recomendadorViewModel;
  late final SeguimientoViewModel _seguimientoViewModel;

  @override
  void initState() {
    super.initState();
    _apiConfig = ApiConfig();
    final apiService = VehiculosApiService(config: _apiConfig);
    _repository = VehiculosRepository(apiService: apiService);
    _authViewModel = AuthViewModel(repository: _repository);
    _catalogoViewModel = CatalogoViewModel(repository: _repository);
    _chatbotViewModel = ChatbotViewModel(repository: _repository);
    _recomendadorViewModel = RecomendadorViewModel(repository: _repository);
    _seguimientoViewModel = SeguimientoViewModel(repository: _repository);
  }

  @override
  void dispose() {
    _apiConfig.dispose();
    _authViewModel.dispose();
    _catalogoViewModel.dispose();
    _chatbotViewModel.dispose();
    _recomendadorViewModel.dispose();
    _seguimientoViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ApexAuto AI — Venta de Vehículos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: HomeShell(
        apiConfig: _apiConfig,
        authViewModel: _authViewModel,
        catalogoViewModel: _catalogoViewModel,
        chatbotViewModel: _chatbotViewModel,
        recomendadorViewModel: _recomendadorViewModel,
        seguimientoViewModel: _seguimientoViewModel,
      ),
    );
  }
}
