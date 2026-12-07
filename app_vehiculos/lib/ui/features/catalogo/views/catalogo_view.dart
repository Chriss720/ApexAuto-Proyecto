import 'package:flutter/material.dart';

import '../../../../data/models/vehiculo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';
import '../../../core/widgets/estado_vista.dart';
import '../view_models/catalogo_view_model.dart';

class CatalogoView extends StatefulWidget {
  const CatalogoView({
    super.key,
    required this.viewModel,
    required this.onVerDetalle,
    required this.onIrAChatbot,
    required this.onIrARecomendador,
  });

  final CatalogoViewModel viewModel;
  final void Function(Vehiculo vehiculo) onVerDetalle;
  final void Function({String? promptInicial}) onIrAChatbot;
  final VoidCallback onIrARecomendador;

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  final _busquedaCtrl = TextEditingController();
  final _hudInputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _catalogoKey = GlobalKey();

  int _dialIndex = 2; // 03 central activo por defecto como en la imagen
  bool _selectorMarcas = true; // true: MARCAS | false: TIPOS

  static const _marcas = <({String nombre, String logo})>[
    (nombre: 'Mercedes-Benz', logo: 'assets/logos/mercedes.png'),
    (nombre: 'Toyota', logo: 'assets/logos/toyota.png'),
    (nombre: 'Mazda', logo: 'assets/logos/mazda.png'),
    (nombre: 'Audi', logo: 'assets/logos/audi.png'),
    (nombre: 'Ford', logo: 'assets/logos/ford.png'),
    (nombre: 'BMW', logo: 'assets/logos/bmw.png'),
    (nombre: 'Nissan', logo: 'assets/logos/nissan.png'),
    (nombre: 'Tesla', logo: 'assets/logos/tesla.png'),
  ];

  static const _tipos = <({String tipo, IconData icon, String desc})>[
    (tipo: 'Compacto', icon: Icons.directions_car_rounded, desc: 'Ciudad & Escuela'),
    (tipo: 'Sedán', icon: Icons.directions_car_filled_outlined, desc: 'Ejecutivo & Híbrido'),
    (tipo: 'SUV', icon: Icons.airport_shuttle_rounded, desc: 'Familia 5-7 Pax'),
    (tipo: 'Pickup', icon: Icons.local_shipping_rounded, desc: 'Trabajo 4x4 & Carga'),
    (tipo: 'Deportivo', icon: Icons.speed_rounded, desc: 'Alto Desempeño'),
    (tipo: 'Eléctrico', icon: Icons.electric_bolt_rounded, desc: 'Cero Emisiones'),
  ];

  static const _telemetria = <({String num, String label, String detail, IconData icon})>[
    (num: '01', label: 'TRI-MOTOR AWD', detail: '1,020 HP Eléctrico', icon: Icons.hub_rounded),
    (num: '02', label: 'AUTONOMÍA', detail: '637 km / carga', icon: Icons.route_rounded),
    (num: '03', label: '0-100 KM/H', detail: 'EN 2.1 SEGUNDOS', icon: Icons.speed_rounded),
    (num: '04', label: 'VEL. MÁXIMA', detail: '320+ KM/H', icon: Icons.trending_up_rounded),
    (num: '05', label: 'BATERÍA & IA', detail: 'Asesor Inteligente', icon: Icons.battery_charging_full_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _busquedaCtrl.text = widget.viewModel.busqueda;
    if (widget.viewModel.items.isEmpty && !widget.viewModel.cargando) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.viewModel.cargar();
      });
    }
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    _hudInputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollACatalogo() {
    final ctx = _catalogoKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final heroVehiculo = vm.heroVehiculo;

        return SingleChildScrollView(
          controller: _scrollCtrl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. HERO CRIMSON SHOWCASE + ARCO CURVO 01..05
              _construirHeroShowcase(heroVehiculo),

              // 2. 2-COLUMN FEATURE CARDS (INTERIORES MONOCROMO)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                    child: _construirTarjetasDestacadas(),
                  ),
                ),
              ),

              // 3. SELECT YOUR CAR BY (BRANDS / TYPES)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                    child: _construirSelectorMarcasYTipos(vm),
                  ),
                ),
              ),

              // 4. TECH RULER DIVIDER
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: TechRulerDivider(),
                  ),
                ),
              ),

              // 5. CAR BY / CATÁLOGO DESDE BD
              Center(
                key: _catalogoKey,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                    child: _construirSeccionCatalogo(vm),
                  ),
                ),
              ),

              // 6. STAY IN TOUCH / ASISTENTE CHATBOT HUD BANNER
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                    child: _construirBannerChatbotHud(),
                  ),
                ),
              ),

              // 7. FOOTER MINIMALISTA OSCURO
              _construirFooter(),
            ],
          ),
        );
      },
    );
  }

  Widget _construirHeroShowcase(Vehiculo? heroVehiculo) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.35),
          radius: 1.05,
          colors: [
            Color(0xFFE0181F),
            Color(0xFF9E080D),
            Color(0xFF420306),
            AppTheme.bgPrimary,
          ],
          stops: [0.0, 0.35, 0.72, 1.0],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
            child: Column(
              children: [
                // Marco biselado Hero con ROADSTER + auto flotante sin fondo
                LayoutBuilder(
                  builder: (context, constraints) {
                    final compacto = constraints.maxWidth < 600;
                    return ChamferedCard(
                      chamfer: 22,
                      backgroundColor: Colors.black.withValues(alpha: 0.12),
                      borderColor: Colors.white.withValues(alpha: 0.25),
                      borderWidth: 1.0,
                      onTap: heroVehiculo != null
                          ? () => widget.onVerDetalle(heroVehiculo)
                          : null,
                      padding: EdgeInsets.fromLTRB(
                        compacto ? 14 : 32,
                        compacto ? 18 : 24,
                        compacto ? 14 : 32,
                        compacto ? 16 : 22,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Puntos decorativos laterales izquierdo/derecho
                          if (!compacto) ...[
                            const Positioned(
                              left: 0,
                              child: _SideReticleDots(),
                            ),
                            const Positioned(
                              right: 0,
                              child: _SideReticleDots(),
                            ),
                          ],
                          Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'ROADSTER',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    fontSize: compacto ? 52 : 92,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: compacto ? 6 : 12,
                                    height: 0.92,
                                  ),
                                ),
                              ),
                              Transform.translate(
                                offset: Offset(0, compacto ? -10 : -22),
                                child: SizedBox(
                                  height: compacto ? 165 : 230,
                                  child: Image.asset(
                                    'assets/cars/tesla_roadster.png',
                                    fit: BoxFit.contain,
                                    filterQuality: FilterQuality.high,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Text(
                  'El Futuro de la Movilidad Inteligente',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: const Text(
                    'Descubre tu próximo vehículo con asesoría IA personalizada por presupuesto, '
                    'uso diario, viajes y pasajeros directamente desde nuestro inventario.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFFE3C8C9),
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: () => widget.onIrAChatbot(),
                      icon: const Icon(Icons.smart_toy_outlined, size: 18),
                      label: const Text('CONSULTAR AL CHATBOT IA'),
                    ),
                    if (heroVehiculo != null)
                      OutlinedButton.icon(
                        onPressed: () => widget.onVerDetalle(heroVehiculo),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                        ),
                        icon: const Icon(Icons.visibility_outlined, size: 17),
                        label: const Text('EXPLORAR ROADSTER'),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                CurvedTelemetryArc(
                  selectedIndex: _dialIndex,
                  items: _telemetria,
                  onSelect: (idx) => setState(() => _dialIndex = idx),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirTarjetasDestacadas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dosCols = constraints.maxWidth >= 700;
        final izquierda = _FeaturePhotoCard(
          imagePath: 'assets/ui/interior_performance.jpg',
          title: 'DISEÑADO PARA\nTU RUTA',
          subtitle:
              'Recomendador IA con reglas de presupuesto, capacidad y terreno para elegir tu segmento.',
          onTap: widget.onIrARecomendador,
        );
        final derecha = _FeaturePhotoCard(
          imagePath: 'assets/ui/interior_smart.jpg',
          title: '· INTELIGENTE\n· INTUITIVO\n· A TU MEDIDA.',
          subtitle:
              'Cuéntale al chatbot si lo buscas para escuela, trabajo o viajes y recibe modelos de la BD.',
          onTap: () => widget.onIrAChatbot(),
        );

        if (dosCols) {
          return Row(
            children: [
              Expanded(child: izquierda),
              const SizedBox(width: 16),
              Expanded(child: derecha),
            ],
          );
        }
        return Column(
          children: [
            izquierda,
            const SizedBox(height: 14),
            derecha,
          ],
        );
      },
    );
  }

  Widget _construirSelectorMarcasYTipos(CatalogoViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeaderBar(
          boldWord: 'ELIGE',
          restWords: 'TU VEHÍCULO POR',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MotorsportFilterPill(
                label: 'MARCAS',
                active: _selectorMarcas,
                onTap: () => setState(() => _selectorMarcas = true),
              ),
              const SizedBox(width: 6),
              MotorsportFilterPill(
                label: 'TIPOS',
                active: !_selectorMarcas,
                onTap: () => setState(() => _selectorMarcas = false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 760
                ? 4
                : (constraints.maxWidth >= 460 ? 2 : 2);
            if (_selectorMarcas) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: 1,
                  crossAxisSpacing: 1,
                  mainAxisExtent: 110,
                ),
                itemCount: _marcas.length,
                itemBuilder: (_, idx) {
                  final marca = _marcas[idx];
                  final activa = vm.marcaFiltro == marca.nombre;
                  return InkWell(
                    onTap: () {
                      vm.cargar(
                        marca: activa ? null : marca.nombre,
                        limpiarMarca: activa,
                        limpiarTipo: true,
                        tab: 'todos',
                      );
                      _scrollACatalogo();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: activa ? const Color(0xFF231012) : AppTheme.bgSecondary,
                        border: Border.all(
                          color: activa ? AppTheme.crimsonBright : AppTheme.borderHairline,
                          width: activa ? 1.4 : 0.8,
                        ),
                      ),
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Image.asset(
                              marca.logo,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            marca.nombre.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: activa ? AppTheme.textPrimary : AppTheme.textMuted,
                              fontSize: 10.5,
                              fontWeight: activa ? FontWeight.w800 : FontWeight.w600,
                              letterSpacing: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: constraints.maxWidth >= 760 ? 3 : 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 86,
              ),
              itemCount: _tipos.length,
              itemBuilder: (_, idx) {
                final t = _tipos[idx];
                final activo = vm.tipoFiltro == t.tipo;
                return ChamferedCard(
                  chamfer: 10,
                  backgroundColor: activo ? const Color(0xFF241013) : AppTheme.surfaceCard,
                  borderColor: activo ? AppTheme.crimsonBright : AppTheme.borderHairline,
                  onTap: () {
                    vm.cargar(
                      tipo: activo ? null : t.tipo,
                      limpiarTipo: activo,
                      limpiarMarca: true,
                      tab: 'todos',
                    );
                    _scrollACatalogo();
                  },
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        t.icon,
                        color: activo ? AppTheme.crimsonBright : AppTheme.textSecondary,
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              t.tipo.toUpperCase(),
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              t.desc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _construirSeccionCatalogo(CatalogoViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeaderBar(
          boldWord: 'CATÁLOGO',
          restWords: 'DE VEHÍCULOS',
          trailing: Wrap(
            spacing: 6,
            children: [
              MotorsportFilterPill(
                label: 'Todos',
                active: vm.tabCatalogo == 'todos' &&
                    vm.marcaFiltro == null &&
                    vm.tipoFiltro == null,
                onTap: () => vm.cargar(
                  tab: 'todos',
                  limpiarMarca: true,
                  limpiarTipo: true,
                ),
              ),
              MotorsportFilterPill(
                label: 'Destacados',
                active: vm.tabCatalogo == 'destacado' &&
                    vm.marcaFiltro == null &&
                    vm.tipoFiltro == null,
                onTap: () => vm.cargar(
                  tab: 'destacado',
                  limpiarMarca: true,
                  limpiarTipo: true,
                ),
              ),
              MotorsportFilterPill(
                label: 'POPULAR',
                active: vm.tabCatalogo == 'popular' &&
                    vm.marcaFiltro == null &&
                    vm.tipoFiltro == null,
                onTap: () => vm.cargar(
                  tab: 'popular',
                  limpiarMarca: true,
                  limpiarTipo: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Barra de búsqueda + chips de filtro activo
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _busquedaCtrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) => vm.cargar(busqueda: v, tab: 'todos'),
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Buscar vehículo por marca, modelo, uso (escuela, viajes) o combustible...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _busquedaCtrl.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _busquedaCtrl.clear();
                            vm.cargar(busqueda: '');
                          },
                          icon: const Icon(Icons.clear_rounded),
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton.icon(
              onPressed: () => vm.cargar(busqueda: _busquedaCtrl.text, tab: 'todos'),
              icon: const Icon(Icons.search_rounded, size: 18),
              label: const Text('BUSCAR'),
            ),
          ],
        ),
        if (vm.marcaFiltro != null || vm.tipoFiltro != null || vm.busqueda.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Filtros activos:',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
              if (vm.marcaFiltro != null)
                Chip(
                  label: Text('Marca: ${vm.marcaFiltro}'),
                  onDeleted: () => vm.cargar(limpiarMarca: true),
                ),
              if (vm.tipoFiltro != null)
                Chip(
                  label: Text('Tipo: ${vm.tipoFiltro}'),
                  onDeleted: () => vm.cargar(limpiarTipo: true),
                ),
              if (vm.busqueda.isNotEmpty)
                Chip(
                  label: Text('Búsqueda: "${vm.busqueda}"'),
                  onDeleted: () {
                    _busquedaCtrl.clear();
                    vm.cargar(busqueda: '');
                  },
                ),
              TextButton(
                onPressed: () {
                  _busquedaCtrl.clear();
                  vm.limpiarFiltros();
                },
                child: const Text(
                  'Ver catálogo completo',
                  style: TextStyle(color: AppTheme.crimsonBright, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        if (vm.cargando)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (vm.error != null)
          EstadoErrorVista(
            mensaje: vm.error!,
            onReintentar: () => vm.cargar(),
          )
        else if (vm.items.isEmpty)
          const EstadoVacioVista(
            titulo: 'Sin coincidencias en la base de datos',
            subtitulo: 'Prueba otro término o presiona "Todos" para ver los 12 vehículos.',
            icono: Icons.search_off_rounded,
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 380,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              mainAxisExtent: 326,
            ),
            itemCount: vm.items.length,
            itemBuilder: (_, idx) {
              final v = vm.items[idx];
              return _TarjetaVehiculoChamfered(
                vehiculo: v,
                onTap: () => widget.onVerDetalle(v),
              );
            },
          ),
      ],
    );
  }

  Widget _construirBannerChatbotHud() {
    return ChamferedCard(
      chamfer: 22,
      backgroundColor: const Color(0xFF151518),
      borderColor: AppTheme.borderMetallic,
      borderWidth: 1.2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final esAncho = constraints.maxWidth >= 720;
          final columnaTexto = Padding(
            padding: const EdgeInsets.fromLTRB(26, 26, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'HABLA CON EL ASESOR IA',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Cuéntanos tu presupuesto, uso (trabajo, escuela, viajes) y número de pasajeros. '
                  'Nuestro chatbot busca en la base de datos el modelo ideal para ti.',
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _hudInputCtrl,
                        onSubmitted: (val) {
                          final q = val.trim();
                          _hudInputCtrl.clear();
                          widget.onIrAChatbot(promptInicial: q.isEmpty ? null : q);
                        },
                        decoration: const InputDecoration(
                          hintText: r'Ej. Tengo $450,000 para la escuela, 4 pasajeros...',
                          contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {
                        final q = _hudInputCtrl.text.trim();
                        _hudInputCtrl.clear();
                        widget.onIrAChatbot(promptInicial: q.isEmpty ? null : q);
                      },
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppTheme.crimsonBright,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.crimsonBright.withValues(alpha: 0.45),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );

          final imagenDerecha = Container(
            height: esAncho ? 230 : 170,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, 0.1),
                radius: 0.9,
                colors: [
                  Color(0xFF2F2F36),
                  Color(0xFF141418),
                ],
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  'assets/cars/banner_coupe.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.crimsonBright, width: 1.8),
                  ),
                  child: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ],
            ),
          );

          if (esAncho) {
            return Row(
              children: [
                Expanded(flex: 5, child: columnaTexto),
                Expanded(flex: 5, child: imagenDerecha),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              columnaTexto,
              imagenDerecha,
            ],
          );
        },
      ),
    );
  }

  Widget _construirFooter() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0C),
        border: Border(top: BorderSide(color: AppTheme.borderHairline)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: const Wrap(
            spacing: 40,
            runSpacing: 22,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 240,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APEXAUTO AI',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3.0,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Plataforma inteligente de venta y recomendación de vehículos conectada a PostgreSQL, Django y Flutter Web/Móvil.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 11.5, height: 1.5),
                    ),
                  ],
                ),
              ),
              _FooterCol(
                titulo: 'MÓDULOS',
                lineas: ['Catálogo en Vivo', 'Asistente Chatbot IA', 'Recomendador .joblib', 'Folios y Cotizaciones'],
              ),
              _FooterCol(
                titulo: 'ARQUITECTURA',
                lineas: ['Django + PostgreSQL', 'Balanceador Nginx :8000', 'Cliente Flutter Web & APK', 'Proyecto 3 · Avance 1'],
              ),
              _FooterCol(
                titulo: 'CONTACTO AGENCIA',
                lineas: ['Av. Tecnológico 1500, Morelia', '+52 443 000 0000', 'asesoria@apexauto.mx'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaVehiculoChamfered extends StatelessWidget {
  const _TarjetaVehiculoChamfered({
    required this.vehiculo,
    required this.onTap,
  });

  final Vehiculo vehiculo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChamferedCard(
      chamfer: 16,
      backgroundColor: const Color(0xFF151518),
      borderColor: AppTheme.borderHairline,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CarSpotlightStage(
            assetPath: vehiculo.assetImagen,
            height: 146,
            heroTag: 'car_${vehiculo.codigo}',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehiculo.marca.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'MODELO: ${vehiculo.modelo.toUpperCase()}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.9,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _InfoLinea(label: 'Precio:', valor: 'Desde ${formatearMxn(vehiculo.precioMxn)}'),
                  _InfoLinea(label: 'Tipo:', valor: '${vehiculo.tipo} · ${vehiculo.pasajeros} Pax'),
                  _InfoLinea(label: 'Motor:', valor: vehiculo.motor),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onTap,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        side: const BorderSide(color: AppTheme.borderMetallic),
                      ),
                      child: const Text(
                        'EXPLORAR VEHÍCULO',
                        style: TextStyle(fontSize: 10.5, letterSpacing: 1.3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLinea extends StatelessWidget {
  const _InfoLinea({required this.label, required this.valor});
  final String label;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RichText(
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
          children: [
            TextSpan(
              text: '$label ',
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
            ),
            TextSpan(text: valor),
          ],
        ),
      ),
    );
  }
}

class _FeaturePhotoCard extends StatelessWidget {
  const _FeaturePhotoCard({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChamferedCard(
      chamfer: 10,
      borderColor: AppTheme.borderHairline,
      onTap: onTap,
      child: SizedBox(
        height: 195,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(imagePath, fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.2),
                    Colors.black.withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 6,
                    child: Text(
                      subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideReticleDots extends StatelessWidget {
  const _SideReticleDots();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _dot(3),
        const SizedBox(height: 10),
        _dot(3),
        const SizedBox(height: 10),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
          ),
          child: Center(child: _dot(3)),
        ),
        const SizedBox(height: 10),
        _dot(3),
      ],
    );
  }

  Widget _dot(double s) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
      );
}

class _FooterCol extends StatelessWidget {
  const _FooterCol({required this.titulo, required this.lineas});
  final String titulo;
  final List<String> lineas;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        for (final l in lineas)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(
              l,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5),
            ),
          ),
      ],
    );
  }
}
