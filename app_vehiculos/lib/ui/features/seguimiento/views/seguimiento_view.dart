import 'package:flutter/material.dart';

import '../../../../data/models/cotizacion.dart';
import '../../../../data/models/vehiculo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';
import '../../../core/widgets/estado_vista.dart';
import '../view_models/seguimiento_view_model.dart';

class SeguimientoView extends StatefulWidget {
  const SeguimientoView({
    super.key,
    required this.viewModel,
  });

  final SeguimientoViewModel viewModel;

  @override
  State<SeguimientoView> createState() => _SeguimientoViewState();
}

class _SeguimientoViewState extends State<SeguimientoView> {
  final _folioCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.viewModel.cargarRecientes();
    });
  }

  @override
  void dispose() {
    _folioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ChamferedCard(
                  chamfer: 16,
                  borderColor: AppTheme.crimsonMid,
                  gradient: const RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.8,
                    colors: [AppTheme.crimsonDark, AppTheme.surfaceCard],
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: const Column(
                    children: [
                      Text(
                        'SEGUIMIENTO DE COTIZACIONES Y FOLIOS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Consulta directa por folio en PostgreSQL / SQLite sin depender de los modelos de IA.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ChamferedCard(
                  chamfer: 14,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _folioCtrl,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.search,
                          onSubmitted: vm.buscarFolio,
                          decoration: const InputDecoration(
                            labelText: 'Código de folio',
                            hintText: 'Ej. VEH-2026-A1B2C3',
                            prefixIcon: Icon(Icons.confirmation_number_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: vm.buscando ? null : () => vm.buscarFolio(_folioCtrl.text),
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: const Text('CONSULTAR'),
                      ),
                    ],
                  ),
                ),
                if (vm.errorBusqueda != null) ...[
                  const SizedBox(height: 12),
                  ChamferedCard(
                    chamfer: 12,
                    borderColor: AppTheme.crimsonBright,
                    backgroundColor: const Color(0xFF281214),
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      vm.errorBusqueda!,
                      style: const TextStyle(color: Color(0xFFFFB4B4)),
                    ),
                  ),
                ],
                if (vm.encontrada != null) ...[
                  const SizedBox(height: 16),
                  _DetalleCotizacionCard(cotizacion: vm.encontrada!),
                ],
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionHeaderBar(boldWord: 'COTIZACIONES', restWords: 'RECIENTES'),
                    IconButton(
                      tooltip: 'Actualizar',
                      onPressed: vm.cargarRecientes,
                      icon: const Icon(Icons.refresh_rounded, color: AppTheme.crimsonBright),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (vm.cargandoLista)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (vm.errorLista != null)
                  EstadoErrorVista(mensaje: vm.errorLista!, onReintentar: vm.cargarRecientes)
                else if (vm.recientes.isEmpty)
                  const EstadoVacioVista(
                    titulo: 'Aún no hay cotizaciones registradas',
                    subtitulo: 'Usa el Recomendador IA o el Chatbot para generar tu primer folio VEH.',
                    icono: Icons.receipt_long_outlined,
                  )
                else
                  ...vm.recientes.map((cot) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ChamferedCard(
                        chamfer: 12,
                        onTap: () {
                          _folioCtrl.text = cot.folio;
                          vm.seleccionarCotizacion(cot);
                        },
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.directions_car_rounded, color: AppTheme.crimsonBright),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${cot.folio} · ${cot.vehiculoNombre.isNotEmpty ? cot.vehiculoNombre : cot.segmentoEtiqueta}',
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    '${cot.clienteContacto} · ${formatearMxn(cot.presupuestoMxn)} · ${cot.pasajeros} Pax',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.crimsonDark,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.crimsonBright),
                              ),
                              child: Text(
                                cot.estado.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetalleCotizacionCard extends StatelessWidget {
  const _DetalleCotizacionCard({required this.cotizacion});
  final CotizacionSolicitud cotizacion;

  @override
  Widget build(BuildContext context) {
    return ChamferedCard(
      chamfer: 14,
      borderColor: AppTheme.crimsonBright,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FOLIO ${cotizacion.folio}',
            style: const TextStyle(
              color: AppTheme.crimsonBright,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            cotizacion.vehiculoNombre.isNotEmpty
                ? cotizacion.vehiculoNombre
                : cotizacion.segmentoEtiqueta,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Comprador: ${cotizacion.clienteContacto} · Presupuesto: ${formatearMxn(cotizacion.presupuestoMxn)} · Uso: ${cotizacion.usoPrincipal} · ${cotizacion.pasajeros} pasajeros',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          Text(
            cotizacion.motivo,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
