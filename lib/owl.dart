import 'dart:math';
import 'package:flutter/material.dart';

const navy = Color(0xFF1D3F6E), gold = Color(0xFFD9B455), ink = Color(0xFF14243B);

class Owl extends StatefulWidget {
  final String mood; // idle, yay, oops
  final double size;
  const Owl({super.key, this.mood = 'idle', this.size = 110});
  @override
  State<Owl> createState() => _OwlState();
}

class _OwlState extends State<Owl> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: c,
        builder: (_, __) {
          final t = c.value * 2 * pi;
          final y = widget.mood == 'yay' ? -sin(t * 4).abs() * 16 : sin(t) * 4;
          final r = widget.mood == 'oops' ? sin(t * 6) * .12 : 0.0;
          return Transform.translate(
            offset: Offset(0, y),
            child: Transform.rotate(
              angle: r,
              child: CustomPaint(size: Size.square(widget.size), painter: OwlPainter(c.value, widget.mood)),
            ),
          );
        },
      );
}

class OwlPainter extends CustomPainter {
  final double t;
  final String mood;
  OwlPainter(this.t, this.mood);
  @override
  void paint(Canvas k, Size s) {
    k.scale(s.width / 120);
    Paint f(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    final flap = mood == 'yay' ? sin(t * 48).abs() * 14 : 0.0;
    k.drawOval(Rect.fromLTWH(6, 66 - flap, 26, 42), f(const Color(0xFF2D568D)));
    k.drawOval(Rect.fromLTWH(88, 66 - flap, 26, 42), f(const Color(0xFF2D568D)));
    k.drawOval(const Rect.fromLTWH(18, 28, 84, 90), f(navy));
    k.drawOval(const Rect.fromLTWH(33, 62, 54, 54), f(const Color(0xFFF3E7C4)));
    final blink = t > .92 && t < .96;
    for (final x in [43.0, 77.0]) {
      k.drawCircle(Offset(x, 58), 17, f(Colors.white));
      k.drawCircle(Offset(x, 58), 17, line(gold, 3));
      if (blink || mood == 'yay') {
        k.drawArc(Rect.fromCircle(center: Offset(x, 60), radius: 8), pi, pi, false, line(ink, 4));
      } else {
        k.drawCircle(Offset(x, mood == 'oops' ? 62 : 58), 7, f(ink));
      }
    }
    k.drawPath(Path()..addPolygon(const [Offset(60, 66), Offset(52, 74), Offset(60, 83), Offset(68, 74)], true), f(gold));
    k.drawPath(Path()..addPolygon(const [Offset(60, 6), Offset(98, 21), Offset(60, 36), Offset(22, 21)], true), f(ink));
    k.drawLine(const Offset(60, 21), const Offset(90, 21), line(gold, 3));
    k.drawLine(const Offset(90, 21), Offset(90 + sin(t * 2 * pi) * 4, 41), line(gold, 3));
  }

  @override
  bool shouldRepaint(OwlPainter old) => true;
}
