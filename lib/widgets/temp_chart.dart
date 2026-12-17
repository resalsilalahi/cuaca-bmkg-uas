import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../utils/helpers.dart';

/// Grafik garis suhu per 3 jam, digambar dengan CustomPainter tanpa package tambahan.
class TempChart extends StatelessWidget {
  final List<Forecast> slots;
  const TempChart({super.key, required this.slots});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _TempPainter(slots, cs.primary, cs.onSurface),
      size: Size.infinite,
    );
  }
}

class _TempPainter extends CustomPainter {
  final List<Forecast> slots;
  final Color line;
  final Color text;

  _TempPainter(this.slots, this.line, this.text);

  static const _padL = 36.0;
  static const _padR = 12.0;
  static const _padT = 16.0;
  static const _padB = 28.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (slots.isEmpty) return;

    final w = size.width - _padL - _padR;
    final h = size.height - _padT - _padB;

    var minT = slots.map((s) => s.suhu).reduce((a, b) => a < b ? a : b);
    var maxT = slots.map((s) => s.suhu).reduce((a, b) => a > b ? a : b);
    if (maxT - minT < 2) {
      minT -= 1;
      maxT += 1;
    }

    double x(int i) =>
        slots.length == 1 ? _padL + w / 2 : _padL + w * i / (slots.length - 1);
    double y(double t) => _padT + h * (1 - (t - minT) / (maxT - minT));

    // Garis dasar horizontal
    final grid = Paint()
      ..color = text.withAlpha(38)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(_padL, _padT), Offset(size.width - _padR, _padT), grid);
    canvas.drawLine(
        Offset(_padL, _padT + h), Offset(size.width - _padR, _padT + h), grid);

    // Garis suhu
    final path = Path();
    for (var i = 0; i < slots.length; i++) {
      final p = Offset(x(i), y(slots[i].suhu));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final dot = Paint()..color = line;
    for (var i = 0; i < slots.length; i++) {
      final p = Offset(x(i), y(slots[i].suhu));
      canvas.drawCircle(p, 4, dot);
      _label(canvas, '${slots[i].suhu.round()}°', Offset(p.dx, p.dy - 20), text,
          center: true);
      _label(canvas, jam(slots[i].local), Offset(p.dx, size.height - _padB + 8), text,
          center: true);
    }

    // Skala suhu minimum dan maksimum di sisi kiri
    _label(canvas, '${maxT.round()}°', const Offset(0, _padT - 6), text);
    _label(canvas, '${minT.round()}°', Offset(0, _padT + h - 6), text);
  }

  void _label(Canvas canvas, String s, Offset at, Color color, {bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontSize: 11, color: color)),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = center ? at.dx - tp.width / 2 : at.dx;
    tp.paint(canvas, Offset(dx, at.dy));
  }

  @override
  bool shouldRepaint(covariant _TempPainter old) =>
      old.slots != slots || old.line != line || old.text != text;
}
