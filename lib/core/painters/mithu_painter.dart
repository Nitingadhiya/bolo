import 'dart:math' as math;

import 'package:flutter/material.dart';

enum MithuMood { idle, happy, oops, sleepy }

/// Mithu the rose-ringed parakeet, drawn on a 90 x 90 grid.
class MithuPainter extends CustomPainter {
  const MithuPainter(this.mood);

  final MithuMood mood;

  static const _green = Color(0xFF5CC08A);
  static const _wing = Color(0xFF3E9B52);
  static const _tail = Color(0xFF2F8A4E);
  static const _belly = Color(0xFFC8F0D4);
  static const _red = Color(0xFFF2545B);
  static const _ink = Color(0xFF1F2A44);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 90, size.height / 90);
    if (mood == MithuMood.oops) {
      canvas.translate(45, 50);
      canvas.rotate(-8 * math.pi / 180);
      canvas.translate(-45, -50);
    }
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(
      Path()
        ..moveTo(38, 80)
        ..lineTo(32, 90)
        ..lineTo(48, 90)
        ..lineTo(44, 80)
        ..close(),
      fill..color = _tail,
    );
    canvas.drawOval(Rect.fromCenter(center: const Offset(45, 58), width: 48, height: 54), fill..color = _green);
    canvas.drawOval(Rect.fromCenter(center: const Offset(46, 64), width: 28, height: 32), fill..color = _belly);
    canvas.drawCircle(const Offset(45, 32), 19, fill..color = _green);
    canvas.drawPath(
      Path()
        ..moveTo(29, 42)
        ..quadraticBezierTo(45, 51, 61, 42),
      stroke
        ..color = _red
        ..strokeWidth = 3.5,
    );
    canvas.drawPath(
      Path()
        ..moveTo(54, 30)
        ..quadraticBezierTo(69, 31, 66, 45)
        ..quadraticBezierTo(61, 39, 54, 38)
        ..close(),
      fill..color = _red,
    );
    canvas.drawLine(
      const Offset(38, 85),
      const Offset(36, 89),
      stroke
        ..color = const Color(0xFFFF9F43)
        ..strokeWidth = 3,
    );
    canvas.drawLine(const Offset(52, 85), const Offset(54, 89), stroke);

    fill.color = _wing;
    if (mood == MithuMood.happy) {
      canvas.drawPath(
        Path()
          ..moveTo(24, 50)
          ..quadraticBezierTo(6, 44, 8, 26)
          ..quadraticBezierTo(20, 34, 24, 50),
        fill,
      );
      canvas.drawPath(
        Path()
          ..moveTo(66, 50)
          ..quadraticBezierTo(84, 44, 82, 26)
          ..quadraticBezierTo(70, 34, 66, 50),
        fill,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(23, 52)
          ..quadraticBezierTo(17, 70, 32, 80)
          ..quadraticBezierTo(31, 65, 23, 52),
        fill,
      );
      canvas.drawPath(
        Path()
          ..moveTo(67, 52)
          ..quadraticBezierTo(73, 70, 58, 80)
          ..quadraticBezierTo(59, 65, 67, 52),
        fill,
      );
    }

    stroke
      ..color = _ink
      ..strokeWidth = 3.2;
    switch (mood) {
      case MithuMood.happy:
        canvas.drawPath(
          Path()
            ..moveTo(42, 29)
            ..quadraticBezierTo(47, 23, 52, 29),
          stroke,
        );
      case MithuMood.sleepy:
        canvas.drawPath(
          Path()
            ..moveTo(43, 28)
            ..quadraticBezierTo(47, 32, 51, 28),
          stroke,
        );
        canvas.drawPath(
          Path()
            ..moveTo(66, 8)
            ..lineTo(74, 8)
            ..lineTo(66, 16)
            ..lineTo(74, 16),
          stroke..strokeWidth = 2.4,
        );
      case MithuMood.idle:
      case MithuMood.oops:
        canvas.drawCircle(const Offset(47, 28), 4.2, fill..color = _ink);
        canvas.drawCircle(const Offset(48.5, 26.5), 1.3, fill..color = Colors.white);
        if (mood == MithuMood.oops) {
          canvas.drawLine(const Offset(41, 20), const Offset(51, 21), stroke..strokeWidth = 2.6);
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MithuPainter oldDelegate) => oldDelegate.mood != mood;
}
