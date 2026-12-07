import 'package:flutter/material.dart';

import '../../../../data/models/vehiculo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';

class VehiculoDetalleView extends StatelessWidget {
  const VehiculoDetalleView({
    super.key,
    required this.vehiculo,
    required this.onEvaluarConRecomendador,
    required this.onPreguntarAlChatbot,
  });

  final Vehiculo vehiculo;
  final VoidCallback onEvaluarConRecomendador;
  final VoidCallback onPreguntarAlChatbot;

  @override
  Widget build(BuildContext context) {
    final accent = AppTheme.colorPorSegmento(vehiculo.segmentoClave);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppTheme.bgPrimary,
        title: Row(
          children: [
            Image.asset(
              vehiculo.assetLogo,
              height: 22,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${vehiculo.marca.toUpperCase()} · ${vehiculo.modelo.toUpperCase()}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final esAncho = constraints.maxWidth >= 860;
                final panelImagen = _construirEscenario(accent);
                final panelSpecs = _construirEspecificaciones(context, accent);

                if (esAncho) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: panelImagen),
                      const SizedBox(width: 22),
                      Expanded(flex: 5, child: panelSpecs),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    panelImagen,
                    const SizedBox(height: 18),
                    panelSpecs,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _construirEscenario(Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChamferedCard(
          chamfer: 20,
          borderColor: AppTheme.borderMetallic,
          gradient: RadialGradient(
            center: const Alignment(0, -0.1),
            radius: 1.0,
            colors: [
              accent.withValues(alpha: 0.35),
              const Color(0xFF1A1A1F),
              AppTheme.bgPrimary,
            ],
          ),
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppTheme.crimsonBright,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '${vehiculo.tipo.toUpperCase()} · ${vehiculo.anio}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  Image.asset(
                    vehiculo.assetLogo,
                    height: 30,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: SizedBox(
                  height: 250,
                  child: Hero(
                    tag: 'car_${vehiculo.codigo}',
                    child: Image.asset(
                      vehiculo.assetImagen,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const TechRulerDivider(),
              const SizedBox(height: 14),
              Text(
                vehiculo.marca.toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.crimsonBright,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                vehiculo.modelo,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                vehiculo.descripcion,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ChamferedCard(
          chamfer: 14,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: AppTheme.crimsonBright, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'USOS IDEALES RECOMENDADOS',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      vehiculo.usosIdeales,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _construirEspecificaciones(BuildContext context, Color accent) {
    final specs = <(String, String, IconData)>[
      ('Motorización', vehiculo.motor, Icons.speed_rounded),
      ('Transmisión', vehiculo.transmision, Icons.settings_input_component_rounded),
      ('Combustible', vehiculo.combustible, Icons.local_gas_station_rounded),
      ('Rendimiento / Autonomía', vehiculo.rendimiento, Icons.eco_rounded),
      ('Capacidad', '${vehiculo.pasajeros} Pasajeros', Icons.groups_rounded),
      ('Aceleración 0-100', vehiculo.aceleracion, Icons.flash_on_rounded),
      ('Cajuela / Carga', vehiculo.cajuela, Icons.luggage_rounded),
      ('Segmento IA', vehiculo.segmentoEtiqueta, Icons.category_rounded),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChamferedCard(
          chamfer: 16,
          padding: const EdgeInsets.all(20),
          borderColor: AppTheme.crimsonMid,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PRECIO DE LISTA',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                formatearMxn(vehiculo.precioMxn),
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Financiamiento estimado desde ${formatearMxn(vehiculo.mensualidadEstimada)} / mes (20% enganche a 48 meses)',
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeaderBar(
          boldWord: 'FICHA',
          restWords: 'TÉCNICA',
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 88,
          ),
          itemCount: specs.length,
          itemBuilder: (_, idx) {
            final item = specs[idx];
            return ChamferedCard(
              chamfer: 10,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(item.$3, size: 14, color: AppTheme.crimsonBright),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.$1.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            onEvaluarConRecomendador();
          },
          icon: const Icon(Icons.receipt_long_rounded, size: 18),
          label: const Text('COTIZAR Y GENERAR FOLIO'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            onPreguntarAlChatbot();
          },
          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
          label: const Text('PREGUNTAR AL ASISTENTE IA'),
        ),
      ],
    );
  }
}
