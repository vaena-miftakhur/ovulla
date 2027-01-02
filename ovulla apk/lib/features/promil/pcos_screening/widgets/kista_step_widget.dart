import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

enum _OvaryMood { neutral, yesCyst, noHealthy }

class KistaOvariumStepWidget extends StatelessWidget {
  final PcosStepConfig base;

  const KistaOvariumStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _pinkLight = Color(0xFFFF85CC);

  _OvaryMood _moodForScore(int? score) {
    if (score == null) return _OvaryMood.neutral;
    if (score == 0) return _OvaryMood.neutral; // Tidak tahu
    if (score == 1) return _OvaryMood.noHealthy; // Tidak
    return _OvaryMood.yesCyst; // Ya
  }

  @override
  Widget build(BuildContext context) {
    final options = base.question.options;
    final mood = _moodForScore(base.selectedScore);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ilustrasi di atas (warna pink, berubah sesuai pilihan)
        SizedBox(
          width: 240,
          height: 156,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: CustomPaint(
              key: ValueKey(mood),
              size: const Size(240, 156),
              painter: _OvaryMoodPainter(
                mood: mood,
                pink: _pink,
                pinkLight: _pinkLight,
                navy: _navy,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Pilihan menurun di bawah ilustrasi (tanpa buletan, card warna navy)
        for (var i = 0; i < options.length; i++) ...[
          Builder(
            builder: (context) {
              final opt = options[i];
              final selected = base.selectedScore == opt.score;
              final label = opt.label.split(' (').first;

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  base.onSelect(opt.score);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? _navy : _navy.withValues(alpha: 0.84),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? _pink : _navy.withValues(alpha: 0.25),
                      width: selected ? 2.0 : 1.0,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: selected ? _pinkLight : Colors.white,
                        ),
                      ),
                      if ((opt.helperText ?? '').isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          opt.helperText!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
          if (i != options.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _OvaryMoodPainter extends CustomPainter {
  final _OvaryMood mood;
  final Color pink;
  final Color pinkLight;
  final Color navy;

  const _OvaryMoodPainter({
    required this.mood,
    required this.pink,
    required this.pinkLight,
    required this.navy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.54;

    final fillPaint = Paint()
      ..color = pink
      ..style = PaintingStyle.fill;

    final softFillPaint = Paint()
      ..color = pinkLight
      ..style = PaintingStyle.fill;

    final outlinePaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Tuba falopi kiri & kanan
    final leftTube = Path()
      ..moveTo(cx - 24, cy - 26)
      ..cubicTo(cx - 58, cy - 48, cx - 96, cy - 36, cx - 96, cy - 6);
    final rightTube = Path()
      ..moveTo(cx + 24, cy - 26)
      ..cubicTo(cx + 58, cy - 48, cx + 96, cy - 36, cx + 96, cy - 6);

    canvas.drawPath(
      leftTube,
      Paint()
        ..color = pink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      rightTube,
      Paint()
        ..color = pink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(leftTube, outlinePaint);
    canvas.drawPath(rightTube, outlinePaint);

    // Badan rahim / uterus
    final uterusPath = Path()
      ..moveTo(cx - 34, cy - 28)
      ..quadraticBezierTo(cx, cy - 42, cx + 34, cy - 28)
      ..quadraticBezierTo(cx + 34, cy + 12, cx + 14, cy + 36)
      ..lineTo(cx + 12, cy + 62)
      ..quadraticBezierTo(cx, cy + 68, cx - 12, cy + 62)
      ..lineTo(cx - 14, cy + 36)
      ..quadraticBezierTo(cx - 34, cy + 12, cx - 34, cy - 28)
      ..close();

    canvas.drawPath(uterusPath, fillPaint);
    canvas.drawPath(uterusPath, outlinePaint);

    // Ovarium kiri & kanan
    final leftOvary = Offset(cx - 94, cy + 8);
    final rightOvary = Offset(cx + 94, cy + 8);

    if (mood == _OvaryMood.yesCyst) {
      // Kista menggembung di sisi ovarium (mengacu foto 1)
      canvas.drawCircle(leftOvary, 24, softFillPaint);
      canvas.drawCircle(
        Offset(leftOvary.dx - 8, leftOvary.dy - 6),
        11,
        fillPaint,
      );
      canvas.drawCircle(leftOvary, 24, outlinePaint);

      canvas.drawCircle(rightOvary, 19, softFillPaint);
      canvas.drawCircle(rightOvary, 19, outlinePaint);

      // Tetesan keringat kecil di atas
      final sweat = Path()
        ..moveTo(cx - 46, cy - 52)
        ..quadraticBezierTo(cx - 40, cy - 40, cx - 48, cy - 36)
        ..quadraticBezierTo(cx - 54, cy - 40, cx - 46, cy - 52);
      canvas.drawPath(sweat, Paint()..color = navy.withValues(alpha: 0.7));
    } else {
      canvas.drawCircle(leftOvary, 18, softFillPaint);
      canvas.drawCircle(leftOvary, 18, outlinePaint);

      canvas.drawCircle(rightOvary, 18, softFillPaint);
      canvas.drawCircle(rightOvary, 18, outlinePaint);
    }

    // Ekspresi wajah di tengah
    final facePaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    switch (mood) {
      case _OvaryMood.noHealthy:
        // Senyum ceria (mengacu foto 2)
        canvas.drawCircle(Offset(cx - 12, cy - 6), 3.6, Paint()..color = navy);
        canvas.drawCircle(Offset(cx + 12, cy - 6), 3.6, Paint()..color = navy);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, cy + 4), width: 18, height: 12),
          0.15 * math.pi,
          0.7 * math.pi,
          false,
          facePaint,
        );
        // Sparkle kecil
        _drawSparkle(canvas, Offset(cx, cy - 58), 7, navy);
        _drawSparkle(canvas, Offset(cx - 66, cy + 44), 6, navy);
        _drawSparkle(canvas, Offset(cx + 66, cy + 44), 6, navy);

      case _OvaryMood.yesCyst:
        // Meringis / kesakitan (mengacu foto 1)
        canvas.drawLine(
          Offset(cx - 18, cy - 11),
          Offset(cx - 7, cy - 6),
          facePaint,
        );
        canvas.drawLine(
          Offset(cx - 18, cy - 2),
          Offset(cx - 7, cy - 6),
          facePaint,
        );
        canvas.drawLine(
          Offset(cx + 18, cy - 11),
          Offset(cx + 7, cy - 6),
          facePaint,
        );
        canvas.drawLine(
          Offset(cx + 18, cy - 2),
          Offset(cx + 7, cy - 6),
          facePaint,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx, cy + 12), width: 22, height: 12),
          math.pi,
          math.pi,
          false,
          facePaint,
        );

      case _OvaryMood.neutral:
        // Wajah datar / netral (tidak tahu)
        canvas.drawCircle(Offset(cx - 12, cy - 6), 3.2, Paint()..color = navy);
        canvas.drawCircle(Offset(cx + 12, cy - 6), 3.2, Paint()..color = navy);
        canvas.drawLine(
          Offset(cx - 10, cy + 9),
          Offset(cx + 10, cy + 9),
          facePaint,
        );
    }
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _OvaryMoodPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.pink != pink ||
      oldDelegate.pinkLight != pinkLight ||
      oldDelegate.navy != navy;
}
