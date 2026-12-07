import 'package:app_vehiculos/data/models/vehiculo.dart';
import 'package:app_vehiculos/data/services/api_config.dart';
import 'package:app_vehiculos/ui/core/theme/app_theme.dart';
import 'package:app_vehiculos/ui/features/auth/view_models/auth_view_model.dart';
import 'package:app_vehiculos/ui/features/auth/views/cuenta_view.dart';
import 'package:app_vehiculos/ui/features/catalogo/view_models/catalogo_view_model.dart';
import 'package:app_vehiculos/ui/features/catalogo/views/catalogo_view.dart';
import 'package:app_vehiculos/ui/features/catalogo/views/vehiculo_detalle_view.dart';
import 'package:app_vehiculos/ui/features/chatbot/view_models/chatbot_view_model.dart';
import 'package:app_vehiculos/ui/features/chatbot/views/chatbot_view.dart';
import 'package:app_vehiculos/ui/features/recomendador/view_models/recomendador_view_model.dart';
import 'package:app_vehiculos/ui/features/recomendador/views/recomendador_view.dart';
import 'package:app_vehiculos/ui/features/seguimiento/view_models/seguimiento_view_model.dart';
import 'package:app_vehiculos/ui/features/seguimiento/views/seguimiento_view.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.apiConfig,
    required this.authViewModel,
    required this.catalogoViewModel,
    required this.chatbotViewModel,
    required this.recomendadorViewModel,
    required this.seguimientoViewModel,
  });

  final ApiConfig apiConfig;
  final AuthViewModel authViewModel;
  final CatalogoViewModel catalogoViewModel;
  final ChatbotViewModel chatbotViewModel;
  final RecomendadorViewModel recomendadorViewModel;
  final SeguimientoViewModel seguimientoViewModel;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indice = 0;

  static const _navItems = <(IconData, String, String)>[
    (Icons.directions_car_filled_rounded, 'CATÁLOGO', 'Catálogo'),
    (Icons.smart_toy_outlined, 'ASISTENTE IA', 'Chat IA'),
    (Icons.auto_awesome_rounded, 'RECOMENDAR', 'Sugerir'),
    (Icons.confirmation_number_outlined, 'FOLIOS', 'Folios'),
    (Icons.person_outline_rounded, 'CUENTA', 'Cuenta'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.catalogoViewModel.cargar();
      widget.authViewModel.comprobarSalud();
    });
  }

  void _abrirDetalle(Vehiculo vehiculo) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VehiculoDetalleView(
          vehiculo: vehiculo,
          onEvaluarConRecomendador: () {
            widget.recomendadorViewModel.preseleccionarVehiculo(vehiculo);
            setState(() => _indice = 2);
          },
          onPreguntarAlChatbot: () {
            setState(() => _indice = 1);
            widget.chatbotViewModel.enviar(
              'Me interesa el ${vehiculo.marca} ${vehiculo.modelo} de \$${vehiculo.precioMxn}. ¿Para qué tipo de uso lo recomiendas?',
            );
          },
        ),
      ),
    );
  }

  void _irAChatbot({String? promptInicial}) {
    setState(() => _indice = 1);
    if (promptInicial != null && promptInicial.trim().isNotEmpty) {
      widget.chatbotViewModel.enviar(promptInicial.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final paginas = <Widget>[
      CatalogoView(
        viewModel: widget.catalogoViewModel,
        onVerDetalle: _abrirDetalle,
        onIrAChatbot: _irAChatbot,
        onIrARecomendador: () => setState(() => _indice = 2),
      ),
      ChatbotView(
        viewModel: widget.chatbotViewModel,
        onVerVehiculo: _abrirDetalle,
      ),
      RecomendadorView(
        viewModel: widget.recomendadorViewModel,
        onVerVehiculo: _abrirDetalle,
        onFolioCreado: (cotizacion) {
          widget.seguimientoViewModel.seleccionarCotizacion(cotizacion);
          widget.seguimientoViewModel.cargarRecientes();
          setState(() => _indice = 3);
        },
      ),
      SeguimientoView(viewModel: widget.seguimientoViewModel),
      CuentaView(
        authViewModel: widget.authViewModel,
        apiConfig: widget.apiConfig,
        onCambiarUrl: () {
          widget.catalogoViewModel.cargar();
          widget.seguimientoViewModel.cargarRecientes();
        },
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final esAncho = constraints.maxWidth >= 820;

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(62),
            child: Container(
              decoration: BoxDecoration(
                color: _indice == 0
                    ? const Color(0xFFB50B11)
                    : AppTheme.bgPrimary,
                border: Border(
                  bottom: BorderSide(
                    color: _indice == 0
                        ? Colors.white.withValues(alpha: 0.14)
                        : AppTheme.borderHairline,
                  ),
                ),
              ),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _indice = 0),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                                SizedBox(width: 6),
                                Text(
                                  'APEXAUTO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 3.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (esAncho) ...[
                            const Spacer(),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(4, (i) {
                                final seleccionado = _indice == i;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6),
                                  child: InkWell(
                                    onTap: () => setState(() => _indice = i),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: seleccionado
                                            ? Colors.black.withValues(alpha: 0.35)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        _navItems[i].$2,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: seleccionado ? 1.0 : 0.82,
                                          ),
                                          fontSize: 11,
                                          fontWeight: seleccionado
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                          const Spacer(),
                          ListenableBuilder(
                            listenable: widget.authViewModel,
                            builder: (context, _) {
                              final user = widget.authViewModel.usuario;
                              return Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (esAncho)
                                    const Text(
                                      'MX',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.4,
                                      ),
                                    ),
                                  if (esAncho) const SizedBox(width: 10),
                                  IconButton(
                                    tooltip: 'Buscar vehículos',
                                    onPressed: () => setState(() => _indice = 0),
                                    icon: const Icon(
                                      Icons.search_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => setState(() => _indice = 4),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.32),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Text(
                                        user != null
                                            ? '@${user.username}'.toUpperCase()
                                            : 'LOGIN',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: IndexedStack(index: _indice, children: paginas),
          bottomNavigationBar: esAncho
              ? null
              : NavigationBar(
                  height: 66,
                  backgroundColor: const Color(0xFF111114),
                  indicatorColor: AppTheme.crimsonBright.withValues(alpha: 0.22),
                  selectedIndex: _indice,
                  onDestinationSelected: (i) => setState(() => _indice = i),
                  destinations: _navItems
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.$1, color: AppTheme.textMuted),
                          selectedIcon: Icon(item.$1, color: AppTheme.crimsonBright),
                          label: item.$3,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }
}
