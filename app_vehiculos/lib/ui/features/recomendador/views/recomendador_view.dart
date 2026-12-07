import 'package:flutter/material.dart';

import '../../../../data/models/cotizacion.dart';
import '../../../../data/models/recomendacion.dart';
import '../../../../data/models/vehiculo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';
import '../view_models/recomendador_view_model.dart';

class RecomendadorView extends StatefulWidget {
  const RecomendadorView({
    super.key,
    required this.viewModel,
    required this.onFolioCreado,
    required this.onVerVehiculo,
  });

  final RecomendadorViewModel viewModel;
  final void Function(CotizacionSolicitud cotizacion) onFolioCreado;
  final void Function(Vehiculo vehiculo) onVerVehiculo;

  @override
  State<RecomendadorView> createState() => _RecomendadorViewState();
}

class _RecomendadorViewState extends State<RecomendadorView> {
  final _formKey = GlobalKey<FormState>();
  final _presupuestoCtrl = TextEditingController(text: '480000');
  final _contactoCtrl = TextEditingController();

  static const _usos = <(String, String)>[
    ('escuela', 'Escuela / Universidad'),
    ('trabajo', 'Trabajo / Oficina'),
    ('viajes', 'Viajes / Carretera'),
    ('ciudad', 'Uso diario en ciudad'),
    ('familia', 'Familia'),
    ('carga', 'Carga / Obra / Campo'),
  ];

  static const _combustibles = <(String, String)>[
    ('indiferente', 'Cualquiera (Indiferente)'),
    ('gasolina', 'Gasolina'),
    ('hibrido', 'Híbrido (Máximo ahorro)'),
    ('electrico', '100% Eléctrico'),
  ];

  static const _terrenos = <(String, String)>[
    ('ciudad', 'Ciudad / Asfalto'),
    ('carretera', 'Autopista / Carretera'),
    ('mixto', 'Mixto (Ciudad + Carretera)'),
    ('terraceria', 'Terracería / Rural'),
  ];

  static const _prioridades = <(String, String)>[
    ('ahorro', 'Ahorro y bajo consumo'),
    ('espacio', 'Espacio interior / Cajuela'),
    ('potencia', 'Potencia y desempeño'),
    ('tecnologia', 'Tecnología y asistencias'),
  ];

  @override
  void dispose() {
    _presupuestoCtrl.dispose();
    _contactoCtrl.dispose();
    super.dispose();
  }

  int? _parsePresupuesto(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    final val = int.tryParse(digits);
    if (val == null || val < 150000) return null;
    return val;
  }

  Future<void> _evaluar() async {
    if (!_formKey.currentState!.validate()) return;
    final pres = _parsePresupuesto(_presupuestoCtrl.text)!;
    await widget.viewModel.evaluar(presupuestoMxn: pres);
  }

  Future<void> _confirmarFolio() async {
    if (!_formKey.currentState!.validate()) return;
    final contacto = _contactoCtrl.text.trim();
    if (contacto.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa tu nombre o ciudad para registrar la cotización.'),
        ),
      );
      return;
    }
    final pres = _parsePresupuesto(_presupuestoCtrl.text)!;
    final creada = await widget.viewModel.confirmarCotizacion(
      presupuestoMxn: pres,
      clienteContacto: contacto,
    );
    if (creada != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cotización registrada con folio ${creada.folio}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          'MOTOR RECOMENDADOR IA + REGLAS DE NEGOCIO',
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
                          'Evalúa tu presupuesto, pasajeros y uso con el modelo entrenado (.joblib) y reglas deterministas de capacidad y alcance financiero.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final esAncho = constraints.maxWidth >= 900;
                      final form = _construirFormulario(vm);
                      final res = _construirResultado(vm);
                      if (esAncho) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: form),
                            const SizedBox(width: 20),
                            Expanded(flex: 6, child: res),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [form, const SizedBox(height: 18), res],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _parResponsivo(Widget left, Widget right) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 460) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [left, const SizedBox(height: 12), right],
          );
        }
        return Row(
          children: [
            Expanded(child: left),
            const SizedBox(width: 10),
            Expanded(child: right),
          ],
        );
      },
    );
  }

  Widget _construirFormulario(RecomendadorViewModel vm) {
    return ChamferedCard(
      chamfer: 16,
      padding: const EdgeInsets.all(22),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeaderBar(
              boldWord: '01',
              restWords: 'PERFIL DEL COMPRADOR',
              trailing: TextButton.icon(
                onPressed: () {
                  _presupuestoCtrl.text = '580000';
                  vm.cargarCasoRegla();
                },
                icon: const Icon(Icons.bolt_rounded, size: 15, color: Color(0xFFFCD34D)),
                label: const Text(
                  'CASO REGLA',
                  style: TextStyle(
                    color: Color(0xFFFCD34D),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _presupuestoCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Presupuesto aproximado (MXN)',
                hintText: 'Ej. 480000',
                prefixIcon: Icon(Icons.attach_money_rounded),
              ),
              validator: (v) => _parsePresupuesto(v ?? '') == null
                  ? 'Ingresa un presupuesto mínimo de \$150,000 MXN'
                  : null,
            ),
            const SizedBox(height: 12),
            _parResponsivo(
              DropdownButtonFormField<int>(
                initialValue: vm.pasajeros,
                isExpanded: true,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(
                  labelText: 'Pasajeros',
                  prefixIcon: Icon(Icons.groups_rounded),
                ),
                items: [2, 4, 5, 6, 7]
                    .map(
                      (n) => DropdownMenuItem(
                        value: n,
                        child: Text('$n pasajeros', overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setPasajeros(v);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: vm.usoPrincipal,
                isExpanded: true,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(labelText: 'Uso principal'),
                items: _usos
                    .map(
                      (u) => DropdownMenuItem(
                        value: u.$1,
                        child: Text(u.$2, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setUsoPrincipal(v);
                },
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: vm.combustible,
              isExpanded: true,
              dropdownColor: AppTheme.surfaceElevated,
              decoration: const InputDecoration(
                labelText: 'Combustible preferido',
                prefixIcon: Icon(Icons.local_gas_station_rounded),
              ),
              items: _combustibles
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.$1,
                      child: Text(c.$2, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) vm.setCombustible(v);
              },
            ),
            const SizedBox(height: 12),
            _parResponsivo(
              DropdownButtonFormField<String>(
                initialValue: vm.terreno,
                isExpanded: true,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(labelText: 'Terreno'),
                items: _terrenos
                    .map(
                      (t) => DropdownMenuItem(
                        value: t.$1,
                        child: Text(t.$2, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setTerreno(v);
                },
              ),
              DropdownButtonFormField<String>(
                initialValue: vm.prioridad,
                isExpanded: true,
                dropdownColor: AppTheme.surfaceElevated,
                decoration: const InputDecoration(labelText: 'Prioridad'),
                items: _prioridades
                    .map(
                      (p) => DropdownMenuItem(
                        value: p.$1,
                        child: Text(p.$2, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) vm.setPrioridad(v);
                },
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: vm.evaluando ? null : _evaluar,
              icon: vm.evaluando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(vm.evaluando ? 'EVALUANDO...' : 'OBTENER RECOMENDACIÓN IA'),
            ),
            const Divider(height: 28),
            const SectionHeaderBar(boldWord: '02', restWords: 'APARTAR / GENERAR FOLIO'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contactoCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del comprador y ciudad',
                hintText: 'Ej. Cristian Mercado - Morelia',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: vm.registrando ? null : _confirmarFolio,
              icon: const Icon(Icons.confirmation_number_outlined, size: 18),
              label: Text(vm.registrando ? 'REGISTRANDO...' : 'CONFIRMAR COTIZACIÓN Y FOLIO'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirResultado(RecomendadorViewModel vm) {
    if (vm.error != null) {
      return ChamferedCard(
        chamfer: 14,
        borderColor: AppTheme.crimsonBright,
        backgroundColor: const Color(0xFF281214),
        padding: const EdgeInsets.all(18),
        child: Text(
          vm.error!,
          style: const TextStyle(color: Color(0xFFFFB4B4)),
        ),
      );
    }

    final rec = vm.recomendacion;
    final folio = vm.ultimaCotizacion;

    if (rec == null && folio == null) {
      return ChamferedCard(
        chamfer: 16,
        padding: const EdgeInsets.all(28),
        child: const Column(
          children: [
            Icon(Icons.directions_car_filled_rounded, size: 52, color: AppTheme.crimsonBright),
            SizedBox(height: 12),
            Text(
              'CONFIGURA TU PERFIL PARA RECIBIR SUGERENCIAS',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'El recomendador predice tu segmento automotriz óptimo y selecciona los modelos compatibles directamente de la base de datos.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (folio != null) ...[
          ChamferedCard(
            chamfer: 14,
            borderColor: AppTheme.crimsonBright,
            backgroundColor: const Color(0xFF221013),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AppTheme.crimsonBright, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FOLIO GENERADO: ${folio.folio}',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${folio.vehiculoNombre} · Estado: ${folio.estado.toUpperCase()}${folio.planB ? ' · PLAN B (CONTINGENCIA)' : ''}',
                        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => widget.onFolioCreado(folio),
                  child: const Text('VER FOLIO →'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (rec != null) ...[
          _ResultadoPanel(
            rec: rec,
            onVerVehiculo: widget.onVerVehiculo,
          ),
        ],
      ],
    );
  }
}

class _ResultadoPanel extends StatelessWidget {
  const _ResultadoPanel({
    required this.rec,
    required this.onVerVehiculo,
  });

  final RecomendacionVehiculoResultado rec;
  final void Function(Vehiculo vehiculo) onVerVehiculo;

  @override
  Widget build(BuildContext context) {
    final pct = (rec.confianza * 100).round();
    return ChamferedCard(
      chamfer: 16,
      borderColor: AppTheme.borderMetallic,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.crimsonBright,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'CONFIANZA IA: $pct%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (rec.corregidoPorReglas)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3A2506),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                  ),
                  child: const Text(
                    'CORREGIDO POR REGLAS',
                    style: TextStyle(
                      color: Color(0xFFFCD34D),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            rec.segmentoEtiqueta,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            rec.motivo,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.45),
          ),
          const SizedBox(height: 10),
          Text(
            'Motor: ${rec.motorIa} · Predicción base: ${rec.segmentoModelo}',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11.5),
          ),
          if (rec.probabilidades.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'RANKING DE PROBABILIDADES DEL MODELO',
              style: TextStyle(
                color: AppTheme.textMuted,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            ...() {
              final entradas = rec.probabilidades.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));
              return entradas.map((e) {
                final pctSeg = (e.value * 100).round();
                final esGanador = e.key == rec.segmentoFinal;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 132,
                        child: Text(
                          e.key.replaceAll('_', ' '),
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: esGanador ? AppTheme.textPrimary : AppTheme.textMuted,
                            fontSize: 11.5,
                            fontWeight: esGanador ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: e.value.clamp(0.0, 1.0),
                            minHeight: 7,
                            backgroundColor: AppTheme.bgSecondary,
                            color: esGanador
                                ? AppTheme.crimsonBright
                                : AppTheme.borderMetallic,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 36,
                        child: Text(
                          '$pctSeg%',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              });
            }(),
          ],
          if (rec.vehiculosSugeridos.isNotEmpty) ...[
            const Divider(height: 24),
            const SectionHeaderBar(
              boldWord: 'OPCIONES',
              restWords: 'COMPATIBLES EN BD',
            ),
            const SizedBox(height: 12),
            ...rec.vehiculosSugeridos.map((v) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ChamferedCard(
                  chamfer: 12,
                  backgroundColor: AppTheme.bgSecondary,
                  onTap: () => onVerVehiculo(v),
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        height: 64,
                        child: Image.asset(v.assetImagen, fit: BoxFit.contain),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${v.marca} ${v.modelo}',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${formatearMxn(v.precioMxn)} · ${v.pasajeros} Pax · ${v.combustible}',
                              style: const TextStyle(
                                color: AppTheme.crimsonBright,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              v.usosIdeales,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
