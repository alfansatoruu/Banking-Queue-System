import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Ilustrasi orang mengantre (dilukis lewat kode, tanpa file gambar).
/// TODO(ASSET): bisa diganti SVG/PNG dari undraw.co bila diinginkan.
class QueueIllustration extends StatelessWidget {
  final double height;
  const QueueIllustration({super.key, this.height = 150});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 280 / 150,
      child: SizedBox(
        height: height,
        child: CustomPaint(painter: _IllustrationPainter()),
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 280, size.height / 150);

    final dark = Paint()..color = const Color(0xFF3A3A4A);
    final rope = Paint()..color = AppColors.accent;

    // pintu
    canvas.drawRect(
      const Rect.fromLTWH(135, 20, 70, 110),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = const Color(0xFFB0B0B0),
    );

    void person(double cx, Color shirt, Color hair, double s) {
      final top = 130 - 105 * s;
      // kaki
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - 11 * s, 92, 9 * s, 38), const Radius.circular(3)),
        dark,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx + 2 * s, 92, 9 * s, 38), const Radius.circular(3)),
        dark,
      );
      // badan
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 15 * s, top + 24 * s, 30 * s, 56 * s),
          const Radius.circular(10),
        ),
        Paint()..color = shirt,
      );
      // kepala + rambut
      canvas.drawCircle(Offset(cx, top + 10 * s), 11 * s,
          Paint()..color = const Color(0xFFE2B48F));
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, top + 10 * s), radius: 12 * s),
        3.14,
        3.14,
        true,
        Paint()..color = hair,
      );
      // tiket di tangan
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(cx + 14 * s, top + 40 * s, 8, 14), const Radius.circular(2)),
        Paint()..color = AppColors.primary,
      );
    }

    person(70, Colors.white, const Color(0xFF2B1B17), 0.95);
    person(112, AppColors.accent, const Color(0xFF2B2B3A), 1.1);
    person(238, const Color(0xFF3A3A4A), const Color(0xFF2B2B3A), 1.0);

    // pagar tali
    canvas.drawRect(const Rect.fromLTWH(14, 106, 252, 6), rope);
    for (final x in [10.0, 150.0, 262.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 98, 5, 34), dark);
    }

    // penanda nomor di atas
    for (final p in [const Offset(70, 12), const Offset(170, 10), const Offset(238, 12)]) {
      canvas.drawCircle(p, 6, Paint()..color = const Color(0xFFD8D8D8));
    }
    canvas.drawCircle(const Offset(170, 10), 7, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
