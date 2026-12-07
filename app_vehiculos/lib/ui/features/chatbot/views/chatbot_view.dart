import 'package:flutter/material.dart';

import '../../../../data/models/chat_mensaje.dart';
import '../../../../data/models/vehiculo.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';
import '../view_models/chatbot_view_model.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({
    super.key,
    required this.viewModel,
    required this.onVerVehiculo,
  });

  final ChatbotViewModel viewModel;
  final void Function(Vehiculo vehiculo) onVerVehiculo;

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  static const _ejemplos = <String>[
    'Tengo \$450,000 para ir a la escuela y somos 4 pasajeros',
    '¿Qué pasa con la garantía si mi auto está en taller según PROFECO?',
    '¿Cuál es el enganche mínimo y el CAT según CONDUSEF?',
    '¿Por qué las reglas corrigieron mi recomendación?',
    'Busco camioneta pickup 4x4 para trabajo pesado, presupuesto \$900,000',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _enviar([String? textoDirecto]) async {
    final msg = (textoDirecto ?? _ctrl.text).trim();
    if (msg.isEmpty) return;
    if (textoDirecto == null) _ctrl.clear();
    await widget.viewModel.enviar(msg);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final ctx = vm.contexto;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Encabezado del Asesor + Perfil capturado en vivo
                  ChamferedCard(
                    chamfer: 14,
                    borderColor: AppTheme.crimsonMid,
                    gradient: const RadialGradient(
                      center: Alignment.topRight,
                      radius: 1.6,
                      colors: [
                        AppTheme.crimsonDark,
                        AppTheme.surfaceCard,
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: AppTheme.crimsonBright,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.smart_toy_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ASISTENTE CONVERSACIONAL DE VENTAS',
                                    style: TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13.5,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Indica tu presupuesto, uso (escuela, trabajo, viajes) y pasajeros; buscaré en la BD el modelo ideal.',
                                    style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Reiniciar chat',
                              onPressed: vm.reiniciarConversacion,
                              icon: const Icon(Icons.refresh_rounded, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        if (ctx.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (ctx['presupuesto_mxn'] != null)
                                _CriterioChip(
                                  label: 'Presupuesto: ${formatearMxn((ctx['presupuesto_mxn'] as num).toInt())}',
                                ),
                              if (ctx['uso_principal'] != null)
                                _CriterioChip(label: 'Uso: ${ctx['uso_principal']}'),
                              if (ctx['pasajeros'] != null)
                                _CriterioChip(label: '${ctx['pasajeros']} Pasajeros'),
                              if (ctx['combustible_preferido'] != null)
                                _CriterioChip(label: 'Motor: ${ctx['combustible_preferido']}'),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Sugerencias rápidas para probar
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _ejemplos.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            label: Text(e, style: const TextStyle(fontSize: 11.5)),
                            backgroundColor: AppTheme.surfaceElevated,
                            side: const BorderSide(color: AppTheme.borderHairline),
                            onPressed: vm.enviando ? null : () => _enviar(e),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Lista de mensajes
                  Expanded(
                    child: ChamferedCard(
                      chamfer: 14,
                      backgroundColor: AppTheme.bgSecondary,
                      child: ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.all(16),
                        itemCount: vm.mensajes.length,
                        itemBuilder: (_, idx) => _BurbujaChat(
                          mensaje: vm.mensajes[idx],
                          onVerVehiculo: widget.onVerVehiculo,
                        ),
                      ),
                    ),
                  ),
                  if (vm.enviando)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(color: AppTheme.crimsonBright),
                    ),
                  const SizedBox(height: 10),
                  // Caja de envío
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _enviar(),
                          decoration: const InputDecoration(
                            hintText: 'Cuéntame tu presupuesto, uso y pasajeros...',
                            prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                        onPressed: vm.enviando ? null : () => _enviar(),
                        icon: const Icon(Icons.send_rounded, size: 17),
                        label: const Text('ENVIAR'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CriterioChip extends StatelessWidget {
  const _CriterioChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.crimsonDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.crimsonBright.withValues(alpha: 0.65)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BurbujaChat extends StatelessWidget {
  const _BurbujaChat({
    required this.mensaje,
    required this.onVerVehiculo,
  });

  final ChatMensaje mensaje;
  final void Function(Vehiculo vehiculo) onVerVehiculo;

  @override
  Widget build(BuildContext context) {
    final esUsuario = mensaje.esUsuario;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            esUsuario ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ChamferedCard(
              chamfer: 12,
              backgroundColor:
                  esUsuario ? AppTheme.crimsonMid : AppTheme.surfaceElevated,
              borderColor:
                  esUsuario ? AppTheme.crimsonBright : AppTheme.borderHairline,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!esUsuario && mensaje.intencion != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        'ASESOR AI · ${mensaje.intencion!.toUpperCase()}',
                        style: const TextStyle(
                          color: AppTheme.crimsonBright,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  Text(
                    mensaje.texto,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  if (!esUsuario && mensaje.fuentesRag.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: mensaje.fuentesRag.map((f) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.bgSecondary,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppTheme.crimsonMid.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Text(
                            'RAG · ${f.archivo} (${f.seccion})',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (mensaje.vehiculos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 215,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: mensaje.vehiculos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, idx) {
                  final v = mensaje.vehiculos[idx];
                  return SizedBox(
                    width: 240,
                    child: ChamferedCard(
                      chamfer: 14,
                      backgroundColor: AppTheme.surfaceCard,
                      borderColor: idx == 0
                          ? AppTheme.crimsonBright
                          : AppTheme.borderHairline,
                      onTap: () => onVerVehiculo(v),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CarSpotlightStage(
                            assetPath: v.assetImagen,
                            height: 102,
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${v.marca} ${v.modelo}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${formatearMxn(v.precioMxn)} · ${v.pasajeros} Pax',
                                  style: const TextStyle(
                                    color: AppTheme.crimsonBright,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${v.tipo} · ${v.rendimiento}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'VER DETALLES →',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
