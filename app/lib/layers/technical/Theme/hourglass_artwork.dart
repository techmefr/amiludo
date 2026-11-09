import 'dart:math' as math;

import 'package:flutter/material.dart';

class HourglassArtwork extends StatelessWidget {
  const HourglassArtwork({
    super.key,
    required this.fraction,
    required this.running,
    required this.smooth,
    required this.stream,
    required this.phase,
    this.inverted = false,
  });
  final double fraction, phase;
  final bool running, smooth, stream, inverted;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _HourglassPainter(
      fraction,
      running,
      smooth,
      stream,
      phase,
      inverted,
      Theme.of(context).colorScheme,
    ),
    child: const SizedBox.expand(),
  );
}

class _HourglassPainter extends CustomPainter {
  const _HourglassPainter(
    this.fraction,
    this.running,
    this.smooth,
    this.stream,
    this.phase,
    this.inverted,
    this.colors,
  );
  final double fraction, phase;
  final bool running, smooth, stream, inverted;
  final ColorScheme colors;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    final glass = Path();
    if (smooth) {
      glass.moveTo(.18, .12);
      glass.cubicTo(.18, .34, .38, .41, .46, .48);
      glass.quadraticBezierTo(.5, .5, .46, .54);
      glass.cubicTo(.38, .61, .18, .68, .18, .88);
      glass.lineTo(.82, .88);
      glass.cubicTo(.82, .68, .62, .61, .54, .54);
      glass.quadraticBezierTo(.49, .5, .54, .48);
      glass.cubicTo(.62, .41, .82, .34, .82, .12);
    } else {
      glass.moveTo(.18, .12);
      glass.lineTo(.46, .49);
      glass.lineTo(.46, .53);
      glass.lineTo(.18, .88);
      glass.lineTo(.82, .88);
      glass.lineTo(.54, .53);
      glass.lineTo(.54, .49);
      glass.lineTo(.82, .12);
    }
    glass.close();
    canvas.drawPath(glass, Paint()..color = colors.surfaceContainerHighest);
    canvas.save();
    canvas.clipPath(glass);
    final amount = fraction.clamp(0.0, 1.0);
    final top = .5 - .38 * math.sqrt(amount);
    final bottom = .5 + .38 * math.sqrt(amount);
    final sand = Paint()..color = colors.primary;
    if (amount > 0) canvas.drawRect(Rect.fromLTRB(.1, top, .9, .5), sand);
    if (amount < 1) canvas.drawRect(Rect.fromLTRB(.1, bottom, .9, .89), sand);
    if (running && stream && amount > 0 && amount < 1) {
      for (var i = 0; i < 9; i++) {
        final progress = (phase + i / 9) % 1;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(
              .5,
              .5 + ((inverted ? top : bottom) - .5) * progress,
            ),
            width: .012,
            height: .012,
          ),
          sand,
        );
      }
    }
    canvas.restore();
    canvas.drawPath(
      glass,
      Paint()
        ..color = colors.onSurfaceVariant
        ..style = PaintingStyle.stroke
        ..strokeWidth = .009,
    );
    final frame = Paint()..color = colors.onSurface;
    for (final y in [.08, .885]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(.16, y, .68, .035),
          const Radius.circular(.012),
        ),
        frame,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HourglassPainter old) =>
      fraction != old.fraction ||
      running != old.running ||
      smooth != old.smooth ||
      stream != old.stream ||
      phase != old.phase ||
      colors != old.colors ||
      inverted != old.inverted;
}
