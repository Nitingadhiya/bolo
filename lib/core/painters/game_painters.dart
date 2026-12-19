import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/content.dart';

/// A balloon on its string, drawn on a 110 x 300 grid.
class BalloonPainter extends CustomPainter {
  const BalloonPainter(this.fill, this.knot);

  final Color fill;
  final Color knot;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 110, size.height / 300);
    final string = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF8A6C64);
    canvas.drawPath(
      Path()
        ..moveTo(55, 140)
        ..quadraticBezierTo(44, 230, 58, 300),
      string,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(55, 70), width: 96, height: 124), Paint()..color = fill);
    canvas.drawPath(
      Path()
        ..moveTo(49, 132)
        ..lineTo(55, 142)
        ..lineTo(61, 132)
        ..close(),
      Paint()..color = knot,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(38, 48), width: 20, height: 36),
      Paint()..color = Colors.white.withValues(alpha: .42),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BalloonPainter old) => old.fill != fill || old.knot != knot;
}

enum ShapeStyle { solid, home, homeFilled }

Path shapePath(ShapeKind kind, Rect r) {
  switch (kind) {
    case ShapeKind.circle:
      return Path()..addOval(r.deflate(4));
    case ShapeKind.square:
      return Path()..addRRect(RRect.fromRectAndRadius(r.deflate(6), Radius.circular(r.width * .16)));
    case ShapeKind.triangle:
      return Path()
        ..moveTo(r.center.dx, r.top + r.height * .1)
        ..lineTo(r.right - r.width * .08, r.bottom - r.height * .14)
        ..lineTo(r.left + r.width * .08, r.bottom - r.height * .14)
        ..close();
    case ShapeKind.star:
      final path = Path();
      final c = r.center;
      final outer = r.width * .47;
      final inner = outer * .48;
      for (var i = 0; i < 10; i++) {
        final rad = i.isEven ? outer : inner;
        final a = -math.pi / 2 + i * math.pi / 5;
        final p = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a) + r.height * .03);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
  }
}

const shapeColors = <ShapeKind, Color>{
  ShapeKind.circle: Color(0xFFFFB938),
  ShapeKind.square: Color(0xFF4C8DF6),
  ShapeKind.triangle: Color(0xFF5CC08A),
  ShapeKind.star: Color(0xFFB57BF2),
};

/// A sorter shape, or its dashed "home", or a home with the shape in it.
class ShapePainter extends CustomPainter {
  const ShapePainter(this.kind, this.style, {this.glow = false});

  final ShapeKind kind;
  final ShapeStyle style;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = shapePath(kind, rect);
    final color = shapeColors[kind]!;
    final rounded = Paint()
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = kind == ShapeKind.triangle || kind == ShapeKind.star ? size.width * .08 : 0;

    if (glow) {
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFFFBE28).withValues(alpha: .7)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }
    switch (style) {
      case ShapeStyle.solid:
      case ShapeStyle.homeFilled:
        canvas.drawPath(
          path,
          rounded
            ..color = color
            ..style = PaintingStyle.fill,
        );
        if (rounded.strokeWidth > 0) canvas.drawPath(path, rounded..style = PaintingStyle.stroke);
        if (style == ShapeStyle.homeFilled) {
          final check = Path()
            ..moveTo(size.width * .33, size.height * .53)
            ..lineTo(size.width * .44, size.height * .64)
            ..lineTo(size.width * .66, size.height * .40);
          canvas.drawPath(
            check,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = size.width * .08
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
        }
      case ShapeStyle.home:
        canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: .6));
        _dashed(
          canvas,
          path,
          Paint()
            ..color = const Color(0xFF7F95B8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeJoin = StrokeJoin.round,
        );
    }
  }

  void _dashed(Canvas canvas, Path path, Paint paint) {
    for (final ui.PathMetric metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, math.min(d + 10, metric.length)), paint);
        d += 18;
      }
    }
  }

  @override
  bool shouldRepaint(ShapePainter old) => old.kind != kind || old.style != style || old.glow != glow;
}

/// A mango or a banana, drawn on a 92 x 100 grid.
class FruitPainter extends CustomPainter {
  const FruitPainter(this.kind, {this.glow = false});

  final FruitKind kind;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 92, size.height / 100);
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF6B4A2E)
      ..strokeWidth = 4;
    if (kind == FruitKind.mango) {
      final body = Path()
        ..moveTo(50, 20)
        ..cubicTo(26, 18, 10, 40, 14, 64)
        ..cubicTo(18, 88, 44, 96, 62, 86)
        ..cubicTo(80, 76, 84, 50, 74, 34)
        ..cubicTo(68, 24, 60, 20, 50, 20)
        ..close();
      if (glow) {
        canvas.drawPath(
          body,
          Paint()
            ..color = const Color(0xFFFFBE28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
      }
      canvas.drawPath(
        Path()
          ..moveTo(52, 18)
          ..quadraticBezierTo(56, 8, 64, 6),
        stem,
      );
      canvas.drawPath(
        Path()
          ..moveTo(56, 14)
          ..quadraticBezierTo(70, 6, 80, 16)
          ..quadraticBezierTo(66, 22, 56, 14),
        Paint()..color = const Color(0xFF5CC08A),
      );
      canvas.drawPath(body, Paint()..color = const Color(0xFFFFB938));
      canvas.drawPath(
        Path()
          ..moveTo(62, 30)
          ..cubicTo(74, 40, 76, 60, 66, 76),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFF8A3D).withValues(alpha: .55),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(30, 46), width: 14, height: 22),
        Paint()..color = Colors.white.withValues(alpha: .35),
      );
    } else {
      final body = Path()
        ..moveTo(72, 16)
        ..cubicTo(78, 50, 60, 84, 20, 86)
        ..cubicTo(14, 86, 12, 80, 18, 78)
        ..cubicTo(48, 70, 62, 46, 62, 18)
        ..close();
      if (glow) {
        canvas.drawPath(
          body,
          Paint()
            ..color = const Color(0xFFFFBE28)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
        );
      }
      canvas.drawLine(const Offset(70, 14), const Offset(76, 8), stem..strokeWidth = 5);
      canvas.drawPath(body, Paint()..color = const Color(0xFFFFD84A));
      canvas.drawPath(
        Path()
          ..moveTo(66, 22)
          ..cubicTo(68, 52, 52, 74, 24, 80),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFE8B830),
      );
      canvas.drawLine(const Offset(18, 78), const Offset(14, 82), stem..strokeWidth = 4);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(FruitPainter old) => old.kind != kind || old.glow != glow;
}
