import 'package:flutter/material.dart';

/// Fondo degradado con sol y montañas dibujadas (no usa imágenes ni Internet).
class MountainBackground extends StatelessWidget {
  const MountainBackground({super.key, required this.colores, required this.child, this.radio = BorderRadius.zero});
  final List<Color> colores;
  final Widget child;
  final BorderRadius radio;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radio,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colores),
        ),
        child: CustomPaint(painter: const _MountainPainter(), child: child),
      ),
    );
  }
}

class _MountainPainter extends CustomPainter {
  const _MountainPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Path cordillera(List<Offset> cimas) {
      final p = Path()..moveTo(0, h);
      for (final c in cimas) {
        p.lineTo(c.dx * w, c.dy * h);
      }
      return p
        ..lineTo(w, h)
        ..close();
    }

    canvas.drawCircle(Offset(w * 0.86, h * 0.26), 18, Paint()..color = const Color(0x40FFD9A0));
    canvas.drawPath(
      cordillera(const [
        Offset(0, 0.82), Offset(0.22, 0.52), Offset(0.38, 0.72), Offset(0.62, 0.42), Offset(0.84, 0.74), Offset(1, 0.6),
      ]),
      Paint()..color = const Color(0x17FFFFFF),
    );
    canvas.drawPath(
      cordillera(const [Offset(0, 0.96), Offset(0.3, 0.74), Offset(0.5, 0.9), Offset(0.74, 0.68), Offset(1, 0.94)]),
      Paint()..color = const Color(0x1CFFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant _MountainPainter oldDelegate) => false;
}
