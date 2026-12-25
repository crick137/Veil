import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// Monochrome architectural dot-matrix backdrop replacing decorative cookie blobs.
class CookieBackdrop extends StatelessWidget {
  const CookieBackdrop({
    super.key,
    required this.running,
    required this.size,
    required this.end,
    required this.top,
  });

  final bool running;
  final double size;
  final double end;
  final double top;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PrecisionMatrixPainter(
          dotColor: colorScheme.onSurface.withValues(
            alpha: running ? 0.08 : 0.04,
          ),
          accentColor: colorScheme.outlineVariant,
          running: running,
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

/// Monochrome architectural dot-matrix backdrop replacing radial glow blobs.
class GlowBackdrop extends StatelessWidget {
  const GlowBackdrop({
    super.key,
    required this.running,
    required this.centerFromEnd,
    required this.buttonSize,
  });

  final bool running;
  final double buttonSize;
  final double centerFromEnd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _PrecisionMatrixPainter(
          dotColor: colorScheme.onSurface.withValues(
            alpha: running ? 0.08 : 0.04,
          ),
          accentColor: colorScheme.outlineVariant,
          running: running,
          textDirection: Directionality.of(context),
        ),
      ),
    );
  }
}

class _PrecisionMatrixPainter extends CustomPainter {
  const _PrecisionMatrixPainter({
    required this.dotColor,
    required this.accentColor,
    required this.running,
    required this.textDirection,
  });

  final Color dotColor;
  final Color accentColor;
  final bool running;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 16.0;
    final paint = Paint()..style = PaintingStyle.fill;
    final rtl = textDirection == TextDirection.rtl;
    final startX = rtl ? 0.0 : size.width * 0.45;
    final endX = rtl ? size.width * 0.55 : size.width;
    for (var y = step; y < size.height - 6; y += step) {
      for (var x = startX; x < endX; x += step) {
        final t = rtl
            ? 1.0 - (x / (size.width * 0.55)).clamp(0.0, 1.0)
            : ((x - startX) / (size.width - startX)).clamp(0.0, 1.0);
        paint.color = dotColor.withValues(alpha: dotColor.a * t);
        canvas.drawRect(Rect.fromLTWH(x, y, 1.5, 1.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_PrecisionMatrixPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.running != running ||
      oldDelegate.textDirection != textDirection;
}
