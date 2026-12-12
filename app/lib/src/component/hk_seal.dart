import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkSeal extends StatelessWidget {
  const HkSeal({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: SealPainter(
          ring: c.sealRing,
          dots: c.sealDots,
          core: c.sealCore,
          simple: size < 32,
        ),
      ),
    );
  }
}

class SealPainter extends CustomPainter {
  SealPainter({
    required this.ring,
    required this.dots,
    required this.core,
    this.simple = false,
    this.progress = 1,
    this.rotation = 0,
    this.pulse = 1,
  });

  final Color ring;
  final Color dots;
  final Color core;
  final bool simple;
  final double progress;
  final double rotation;
  final double pulse;

  static double _segment(double t, double start, double end) =>
      ((t - start) / (end - start)).clamp(0.0, 1.0);

  static double _pop(double t) => t == 0 ? 0 : Curves.easeOutBack.transform(t);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 96;
    final center = Offset(size.width / 2, size.height / 2);
    final ringT = Curves.easeOut.transform(_segment(progress, 0, 0.27));

    canvas.drawCircle(center, (simple ? 44 : 40) * unit * (0.6 + 0.4 * ringT),
        Paint()..color = ring.withValues(alpha: ringT));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final dotPaint = Paint()..color = dots;
    final outer = simple ? 6 : 12;
    for (var i = 0; i < outer; i++) {
      final start = 0.19 + i * 0.023;
      final s = _pop(_segment(progress, start, start + 0.13));
      if (s <= 0) continue;
      final a = (i * 360 / outer - 90) * math.pi / 180;
      canvas.drawCircle(Offset(28 * unit * math.cos(a), 28 * unit * math.sin(a)),
          (simple ? 5.0 : 3.2) * unit * s, dotPaint);
    }
    if (!simple) {
      for (var i = 0; i < 6; i++) {
        final start = 0.48 + i * 0.02;
        final s = _pop(_segment(progress, start, start + 0.13));
        if (s <= 0) continue;
        final a = (i * 60 - 90) * math.pi / 180;
        canvas.drawCircle(Offset(17 * unit * math.cos(a), 17 * unit * math.sin(a)),
            1.9 * unit * s, dotPaint);
      }
    }
    canvas.restore();

    final coreT = _pop(_segment(progress, 0.62, 0.8));
    if (coreT > 0) {
      canvas.drawCircle(center, (simple ? 11 : 8) * unit * coreT * pulse,
          Paint()..color = core);
    }
  }

  @override
  bool shouldRepaint(SealPainter old) =>
      old.progress != progress ||
      old.rotation != rotation ||
      old.pulse != pulse ||
      old.ring != ring ||
      old.dots != dots ||
      old.core != core;
}

class ProgressSealPainter extends CustomPainter {
  ProgressSealPainter({
    required this.progress,
    required this.ring,
    required this.dotOn,
    required this.dotOff,
    required this.core,
    this.pulse = 1,
  });

  final double progress;
  final Color ring;
  final Color dotOn;
  final Color dotOff;
  final Color core;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 96;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 40 * unit, Paint()..color = ring);
    final lit = progress * 12;
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      final t = (lit - i).clamp(0.0, 1.0);
      final color = Color.lerp(dotOff, dotOn, t)!;
      canvas.drawCircle(
        center + Offset(28 * unit * math.cos(a), 28 * unit * math.sin(a)),
        3.4 * unit * (1 + 0.15 * t),
        Paint()..color = color,
      );
    }
    canvas.drawCircle(center, 8 * unit * pulse, Paint()..color = core);
  }

  @override
  bool shouldRepaint(ProgressSealPainter old) => old.progress != progress || old.pulse != pulse;
}
