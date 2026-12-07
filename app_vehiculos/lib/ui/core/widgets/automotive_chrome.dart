import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tarjeta con esquinas biseladas a 45° y borde metálico sutil estilo motorsport.
class ChamferedCard extends StatelessWidget {
  const ChamferedCard({
    super.key,
    required this.child,
    this.chamfer = 18.0,
    this.padding = EdgeInsets.zero,
    this.backgroundColor = AppTheme.surfaceCard,
    this.borderColor = AppTheme.borderHairline,
    this.borderWidth = 1.1,
    this.gradient,
    this.onTap,
  });

  final Widget child;
  final double chamfer;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final Gradient? gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(chamfer),
      side: BorderSide(color: borderColor, width: borderWidth),
    );
    final inner = Container(
      padding: padding,
      decoration: gradient != null
          ? BoxDecoration(gradient: gradient)
          : BoxDecoration(color: backgroundColor),
      child: child,
    );

    if (onTap == null) {
      return Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: inner,
      );
    }

    return Material(
      color: Colors.transparent,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppTheme.crimsonBright.withValues(alpha: 0.16),
        highlightColor: AppTheme.crimsonBright.withValues(alpha: 0.08),
        child: inner,
      ),
    );
  }
}

/// Escenario de estudio radial para fotos de vehículos sin fondo.
class CarSpotlightStage extends StatelessWidget {
  const CarSpotlightStage({
    super.key,
    required this.assetPath,
    this.height = 148,
    this.glowColor = const Color(0xFF43434D),
    this.heroTag,
  });

  final String assetPath;
  final double height;
  final Color glowColor;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final img = Image.asset(
      assetPath,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => const Icon(
        Icons.directions_car_filled_rounded,
        size: 64,
        color: AppTheme.textMuted,
      ),
    );

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, 0.05),
          radius: 0.9,
          colors: [
            glowColor.withValues(alpha: 0.55),
            const Color(0xFF1D1D22),
            const Color(0xFF151519),
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: heroTag != null ? Hero(tag: heroTag!, child: img) : img,
    );
  }
}

/// Encabezado de sección con barra vertical carmesí y pestañas a la derecha.
class SectionHeaderBar extends StatelessWidget {
  const SectionHeaderBar({
    super.key,
    required this.boldWord,
    required this.restWords,
    this.trailing,
  });

  final String boldWord;
  final String restWords;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      spacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 3,
              height: 20,
              decoration: BoxDecoration(
                color: AppTheme.crimsonBright,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.crimsonBright.withValues(alpha: 0.65),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 17,
                  letterSpacing: 2.0,
                  color: AppTheme.textPrimary,
                ),
                children: [
                  TextSpan(
                    text: boldWord,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  if (restWords.isNotEmpty)
                    TextSpan(
                      text: ' $restWords',
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        ?trailing,
      ],
    );
  }
}

/// Pill selector rojo carmesí o neutro para filtros (`MARCAS` / `TIPOS`, `POPULAR`).
class MotorsportFilterPill extends StatelessWidget {
  const MotorsportFilterPill({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.crimsonBright : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppTheme.crimsonBright.withValues(alpha: 0.45),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            color: active ? AppTheme.textPrimary : AppTheme.textMuted,
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w500,
            letterSpacing: 1.4,
          ),
        ),
      ),
    );
  }
}

/// Regla divisoria técnica horizontal con marcas milimétricas (`| . . . . | . . . . |`).
class TechRulerDivider extends StatelessWidget {
  const TechRulerDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 18,
      width: double.infinity,
      child: CustomPaint(painter: _RulerPainter()),
    );
  }
}

class _RulerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = AppTheme.borderHairline
      ..strokeWidth = 1;
    final majorPaint = Paint()
      ..color = AppTheme.textSubtle
      ..strokeWidth = 1.2;

    final y = size.height - 1;
    canvas.drawLine(Offset(0, y), Offset(size.width, y), basePaint);

    const step = 18.0;
    final count = (size.width / step).floor();
    for (var i = 0; i <= count; i++) {
      final x = i * step;
      final isMajor = i % 6 == 0;
      final tickH = isMajor ? 11.0 : 4.0;
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y - tickH),
        isMajor ? majorPaint : basePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Arco curvo luminoso de telemetría (01..05) debajo del vehículo Hero.
class CurvedTelemetryArc extends StatelessWidget {
  const CurvedTelemetryArc({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<({String num, String label, String detail, IconData icon})> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 36,
          width: double.infinity,
          child: CustomPaint(painter: _CrimsonGlowArcPainter()),
        ),
        const SizedBox(height: 6),
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 680;
            if (isCompact) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: List.generate(items.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _TelemetryWedge(
                        item: items[i],
                        active: i == selectedIndex,
                        width: 126,
                        onTap: () => onSelect(i),
                      ),
                    );
                  }),
                ),
              );
            }
            return Row(
              children: List.generate(items.length, (i) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _TelemetryWedge(
                      item: items[i],
                      active: i == selectedIndex,
                      onTap: () => onSelect(i),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}

class _TelemetryWedge extends StatelessWidget {
  const _TelemetryWedge({
    required this.item,
    required this.active,
    required this.onTap,
    this.width,
  });

  final ({String num, String label, String detail, IconData icon}) item;
  final bool active;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ChamferedCard(
        chamfer: 10,
        backgroundColor: active ? const Color(0xFF1F1215) : const Color(0xFF161619),
        borderColor: active ? AppTheme.crimsonBright : AppTheme.borderHairline,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.num,
                  style: TextStyle(
                    color: active ? AppTheme.crimsonBright : AppTheme.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  item.icon,
                  size: 16,
                  color: active ? AppTheme.textPrimary : AppTheme.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? AppTheme.textPrimary : AppTheme.textSecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.detail,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CrimsonGlowArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 4)
      ..quadraticBezierTo(size.width / 2, size.height * 1.15, size.width, 4);

    final glow = Paint()
      ..color = AppTheme.crimsonBright.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final core = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x33E11D24),
          Color(0xFFFF383E),
          Color(0x33E11D24),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    canvas.drawPath(path, glow);
    canvas.drawPath(path, core);

    // Pequeños ticks sobre la curva
    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (var i = 1; i < 20; i++) {
      final t = i / 20.0;
      final x = size.width * t;
      final y = (1 - t) * (1 - t) * 4 + 2 * (1 - t) * t * (size.height * 1.15) + t * t * 4;
      final yCtrl = (1 - t) * (size.height * 0.57 + 2);
      final pos = Offset(x, (y + yCtrl) / 2 - 4);
      final angle = (t - 0.5) * math.pi * 0.25;
      canvas.drawLine(
        pos,
        pos + Offset(math.sin(angle) * 4, math.cos(angle) * 4),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
