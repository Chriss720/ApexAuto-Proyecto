import 'package:flutter/material.dart';

import '../../../../data/services/api_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/automotive_chrome.dart';
import '../view_models/auth_view_model.dart';

class CuentaView extends StatefulWidget {
  const CuentaView({
    super.key,
    required this.authViewModel,
    required this.apiConfig,
    required this.onCambiarUrl,
  });

  final AuthViewModel authViewModel;
  final ApiConfig apiConfig;
  final VoidCallback onCambiarUrl;

  @override
  State<CuentaView> createState() => _CuentaViewState();
}

class _CuentaViewState extends State<CuentaView> {
  final _formKey = GlobalKey<FormState>();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  late final TextEditingController _urlCtrl;
  bool _modoRegistro = false;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.apiConfig.baseUrl);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.authViewModel.comprobarSalud();
    });
  }

  @override
  void dispose() {
    _userCtrl.dispose();
    _passCtrl.dispose();
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarAuth() async {
    if (!_formKey.currentState!.validate()) return;
    if (_modoRegistro) {
      await widget.authViewModel.registrar(
        username: _userCtrl.text.trim(),
        nombre: _nombreCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );
    } else {
      await widget.authViewModel.login(
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.authViewModel, widget.apiConfig]),
      builder: (context, _) {
        final vm = widget.authViewModel;
        final usuario = vm.usuario;
        final conectado = vm.salud != null;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ChamferedCard(
                  chamfer: 16,
                  borderColor: AppTheme.crimsonMid,
                  gradient: const RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.6,
                    colors: [AppTheme.crimsonDark, AppTheme.surfaceCard],
                  ),
                  padding: const EdgeInsets.all(22),
                  child: usuario != null
                      ? Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppTheme.crimsonBright,
                              child: Text(
                                usuario.nombre.isNotEmpty
                                    ? usuario.nombre[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    usuario.nombre,
                                    style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '@${usuario.username}${usuario.email.isNotEmpty ? ' · ${usuario.email}' : ''}',
                                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12.5),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton(
                              onPressed: vm.cerrarSesion,
                              child: const Text('CERRAR SESIÓN'),
                            ),
                          ],
                        )
                      : Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SectionHeaderBar(
                                boldWord: _modoRegistro ? 'CREAR' : 'INICIAR',
                                restWords: 'SESIÓN EN APEXAUTO',
                                trailing: TextButton(
                                  onPressed: () {
                                    vm.limpiarError();
                                    setState(() => _modoRegistro = !_modoRegistro);
                                  },
                                  child: Text(
                                    _modoRegistro ? 'Ya tengo cuenta' : 'Registrarme',
                                    style: const TextStyle(color: AppTheme.crimsonBright),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _userCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Usuario',
                                  prefixIcon: Icon(Icons.person_outline_rounded),
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().length < 3) ? 'Mínimo 3 caracteres' : null,
                              ),
                              if (_modoRegistro) ...[
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nombreCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Nombre completo',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _emailCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Correo electrónico',
                                    prefixIcon: Icon(Icons.email_outlined),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _passCtrl,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Contraseña',
                                  prefixIcon: Icon(Icons.lock_outline_rounded),
                                ),
                                validator: (v) =>
                                    (v == null || v.length < 4) ? 'Mínimo 4 caracteres' : null,
                              ),
                              if (vm.error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  vm.error!,
                                  style: const TextStyle(color: Color(0xFFFF8A8A), fontSize: 12.5),
                                ),
                              ],
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: vm.cargando ? null : _enviarAuth,
                                child: Text(
                                  vm.cargando
                                      ? 'PROCESANDO...'
                                      : (_modoRegistro ? 'CREAR CUENTA' : 'ENTRAR'),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 18),
                ChamferedCard(
                  chamfer: 14,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeaderBar(
                        boldWord: 'CONEXIÓN',
                        restWords: 'GATEWAY & MICROSERVICIOS',
                        trailing: Text(
                          'v${ApiConfig.appVersion}',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            conectado ? Icons.check_circle_rounded : Icons.cloud_off_rounded,
                            color: conectado ? const Color(0xFF4ADE80) : AppTheme.crimsonBright,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              conectado
                                  ? 'Conectado (${vm.salud!.servicio} · BD: ${vm.salud!.baseDatos})'
                                  : 'Sin conexión a ${widget.apiConfig.baseUrl}',
                              style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12.5),
                            ),
                          ),
                        ],
                      ),
                      if (conectado && vm.salud!.microservicios.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: vm.salud!.microservicios.entries.map((e) {
                            final ok = e.value == 'ok';
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: ok
                                    ? const Color(0xFF0F291A)
                                    : const Color(0xFF331417),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: ok
                                      ? const Color(0xFF4ADE80)
                                      : AppTheme.crimsonBright,
                                ),
                              ),
                              child: Text(
                                '${e.key.toUpperCase()}: ${e.value.toUpperCase()}',
                                style: TextStyle(
                                  color: ok ? const Color(0xFF86EFAC) : const Color(0xFFFFB4B4),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        controller: _urlCtrl,
                        decoration: InputDecoration(
                          labelText: 'URL base (${widget.apiConfig.plataformaEtiqueta})',
                          helperText: 'Web: http://localhost:8000 · Android Emulador: http://10.0.2.2:8000',
                          prefixIcon: const Icon(Icons.link_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              widget.apiConfig.updateBaseUrl(_urlCtrl.text);
                              vm.comprobarSalud();
                              widget.onCambiarUrl();
                            },
                            icon: const Icon(Icons.save_outlined, size: 17),
                            label: const Text('GUARDAR Y PROBAR'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              widget.apiConfig.resetDefault();
                              _urlCtrl.text = widget.apiConfig.baseUrl;
                              vm.comprobarSalud();
                              widget.onCambiarUrl();
                            },
                            icon: const Icon(Icons.restart_alt_rounded, size: 17),
                            label: const Text('POR DEFECTO'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
