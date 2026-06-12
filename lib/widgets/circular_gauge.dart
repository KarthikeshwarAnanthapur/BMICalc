import 'dart:math';
import 'package:flutter/material.dart';

class CircularGauge extends StatelessWidget {
  final double bmi;
  final double minBmi;
  final double maxBmi;

  const CircularGauge({
    Key? key,
    required this.bmi,
    this.minBmi = 10,
    this.maxBmi = 40,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final clampedBmi = bmi.clamp(minBmi, maxBmi);
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: minBmi, end: clampedBmi),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return CustomPaint(
          size: const Size(200, 200),
          painter: GaugePainter(
            bmi: value,
            minBmi: minBmi,
            maxBmi: maxBmi,
            labelColor: theme.colorScheme.onBackground,
          ),
        );
      },
    );
  }
}

class GaugePainter extends CustomPainter {
  final double bmi;
  final double minBmi;
  final double maxBmi;
  final Color labelColor;

  GaugePainter({
    required this.bmi,
    required this.minBmi,
    required this.maxBmi,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;
    const strokeWidth = 14.0;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // 240-degree arc centered at the top
    const startAngle = 5 * pi / 6;
    const sweepAngle = 4 * pi / 3;

    final totalRange = maxBmi - minBmi;
    final uwRatio = (18.5 - minBmi) / totalRange;
    final normRatio = (25.0 - 18.5) / totalRange;
    final owRatio = (30.0 - 25.0) / totalRange;
    final obeseRatio = (maxBmi - 30.0) / totalRange;

    // Paints
    final paintUW = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = Colors.lightBlueAccent;

    final paintNorm = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = Colors.green;

    final paintOW = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = Colors.orangeAccent;

    final paintObese = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = Colors.deepOrange;

    // Draw arcs
    final uwSweep = sweepAngle * uwRatio;
    canvas.drawArc(rect, startAngle, uwSweep, false, paintUW);

    final normSweep = sweepAngle * normRatio;
    canvas.drawArc(rect, startAngle + uwSweep, normSweep, false, paintNorm);

    final owSweep = sweepAngle * owRatio;
    canvas.drawArc(rect, startAngle + uwSweep + normSweep, owSweep, false, paintOW);

    final obeseSweep = sweepAngle * obeseRatio;
    canvas.drawArc(rect, startAngle + uwSweep + normSweep + owSweep, obeseSweep, false, paintObese);

    // Draw the Needle Pointer
    final bmiFraction = (bmi - minBmi) / totalRange;
    final needleAngle = startAngle + sweepAngle * bmiFraction;

    final needlePaint = Paint()
      ..color = labelColor
      ..style = PaintingStyle.fill;

    // Draw center pin
    canvas.drawCircle(center, 10, needlePaint);
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);

    // Draw pointer needle shape
    final path = Path();
    final needleLength = radius - 8;
    final tip = Offset(
      center.dx + needleLength * cos(needleAngle),
      center.dy + needleLength * sin(needleAngle),
    );
    final baseLeft = Offset(
      center.dx + 5 * cos(needleAngle - pi / 2),
      center.dy + 5 * sin(needleAngle - pi / 2),
    );
    final baseRight = Offset(
      center.dx + 5 * cos(needleAngle + pi / 2),
      center.dy + 5 * sin(needleAngle + pi / 2),
    );

    path.moveTo(baseLeft.dx, baseLeft.dy);
    path.lineTo(tip.dx, tip.dy);
    path.lineTo(baseRight.dx, baseRight.dy);
    path.close();

    canvas.drawPath(path, needlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
