import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'automotive_chrome.dart';

class EstadoErrorVista extends StatelessWidget {
  const EstadoErrorVista({
    super.key,
    required this.mensaje,
    required this.onReintentar,
  });

  final String mensaje;
  final VoidCallback onReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ChamferedCard(
            chamfer: 14,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_off_rounded,
                  size: 42,
                  color: AppTheme.crimsonBright,
                ),
                const SizedBox(height: 14),
                const Text(
                  'SIN CONEXIÓN CON EL SERVIDOR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mensaje,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onReintentar,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('REINTENTAR'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EstadoVacioVista extends StatelessWidget {
  const EstadoVacioVista({
    super.key,
    required this.titulo,
    required this.subtitulo,
    this.icono = Icons.directions_car_outlined,
  });

  final String titulo;
  final String subtitulo;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 48, color: AppTheme.textSubtle),
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitulo,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
