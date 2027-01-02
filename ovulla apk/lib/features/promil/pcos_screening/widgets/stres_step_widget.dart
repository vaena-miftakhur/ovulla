import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_question.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

class StresMentalStepWidget extends StatelessWidget {
  final PcosStepConfig base;

  const StresMentalStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _pinkSoft = Color(0xFFFFB3DF);

  @override
  Widget build(BuildContext context) {
    final options = base.question.options;
    final noOpt = options.first;
    final yesOpt = options.length > 1 ? options[1] : options.first;

    final selectedScore = base.selectedScore;
    final isNoSelected = selectedScore == noOpt.score;
    final isYesSelected = selectedScore == yesOpt.score;
    // Default saat awal tampil: ekspresi stres (seperti bagian atas foto 1)
    final isStressed = !isNoSelected;

    Widget tile({
      required PcosOption
      option, // ganti tipe sesuai definisi di pcos_step_base.dart bila perlu
      required IconData badgeIcon,
      required String title,
      required bool selected,
    }) {
      return Expanded(
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            base.onSelect(option.score);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 132),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: selected ? _navy : _navy.withValues(alpha: 0.88),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? _pink : _navy.withValues(alpha: 0.25),
                width: selected ? 2.2 : 1.1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? _pink.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    badgeIcon,
                    size: 22,
                    color: selected ? _pinkSoft : Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: selected ? _pinkSoft : Colors.white,
                  ),
                ),
                if ((option.helperText ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    option.helperText!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 220,
          height: 168,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: CustomPaint(
              key: ValueKey(isStressed),
              size: const Size(220, 168),
              painter: _BrainMoodPainter(
                isStressed: isStressed,
                pink: _pink,
                pinkSoft: _pinkSoft,
                navy: _navy,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            tile(
              option: yesOpt,
              badgeIcon: Icons.check_rounded,
              title: 'Ya',
              selected: isYesSelected,
            ),
            const SizedBox(width: 12),
            tile(
              option: noOpt,
              badgeIcon: Icons.close_rounded,
              title: 'Tidak',
              selected: isNoSelected,
            ),
          ],
        ),
      ],
    );
  }
}

class _BrainMoodPainter extends CustomPainter {
  final bool isStressed;
  final Color pink;
  final Color pinkSoft;
  final Color navy;

  const _BrainMoodPainter({
    required this.isStressed,
    required this.pink,
    required this.pinkSoft,
    required this.navy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.58;

    final limbPaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    // Kaki kecil di bawah
    canvas.drawLine(
      Offset(cx - 24, cy + 34),
      Offset(cx - 24, cy + 54),
      limbPaint,
    );
    canvas.drawLine(
      Offset(cx + 24, cy + 34),
      Offset(cx + 24, cy + 54),
      limbPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - 28, cy + 56), width: 20, height: 10),
      Paint()..color = navy,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx + 28, cy + 56), width: 20, height: 10),
      Paint()..color = navy,
    );

    // Badan otak (lobus bergelombang ala referensi)
    final brainPath = Path()
      ..moveTo(cx - 58, cy + 6)
      ..cubicTo(cx - 72, cy - 18, cx - 54, cy - 46, cx - 26, cy - 44)
      ..cubicTo(cx - 14, cy - 58, cx + 14, cy - 58, cx + 26, cy - 44)
      ..cubicTo(cx + 54, cy - 46, cx + 72, cy - 18, cx + 58, cy + 6)
      ..cubicTo(cx + 68, cy + 28, cx + 44, cy + 44, cx + 14, cy + 40)
      ..cubicTo(cx + 4, cy + 46, cx - 4, cy + 46, cx - 14, cy + 40)
      ..cubicTo(cx - 44, cy + 44, cx - 68, cy + 28, cx - 58, cy + 6)
      ..close();

    canvas.drawPath(brainPath, Paint()..color = pinkSoft);
    canvas.drawPath(
      brainPath,
      Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Lipatan/garis lekukan otak tipis
    final foldPaint = Paint()
      ..color = pink.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - 38, cy - 18), width: 26, height: 18),
      0.2,
      2.6,
      false,
      foldPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + 38, cy - 18), width: 26, height: 18),
      0.4,
      2.6,
      false,
      foldPaint,
    );

    final facePaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    if (isStressed) {
      // Tangan memegang kepala (mengacu bagian atas foto 1)
      canvas.drawLine(
        Offset(cx - 56, cy - 4),
        Offset(cx - 48, cy - 44),
        limbPaint,
      );
      canvas.drawLine(
        Offset(cx + 56, cy - 4),
        Offset(cx + 48, cy - 44),
        limbPaint,
      );

      // Garis kusut di atas kepala
      final scribble = Path()
        ..moveTo(cx - 24, cy - 62)
        ..lineTo(cx + 22, cy - 72)
        ..lineTo(cx - 18, cy - 78)
        ..lineTo(cx + 24, cy - 86)
        ..lineTo(cx - 10, cy - 92);
      canvas.drawPath(
        scribble,
        Paint()
          ..color = navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

      // Tetesan keringat di kanan
      final sweat = Path()
        ..moveTo(cx + 68, cy - 28)
        ..quadraticBezierTo(cx + 76, cy - 14, cx + 68, cy - 8)
        ..quadraticBezierTo(cx + 60, cy - 14, cx + 68, cy - 28);
      canvas.drawPath(sweat, Paint()..color = pink);

      // Mata cemas & mulut meringis
      canvas.drawCircle(Offset(cx - 16, cy - 4), 4.2, Paint()..color = navy);
      canvas.drawCircle(Offset(cx + 16, cy - 4), 4.2, Paint()..color = navy);
      canvas.drawLine(
        Offset(cx - 24, cy - 15),
        Offset(cx - 10, cy - 11),
        facePaint,
      );
      canvas.drawLine(
        Offset(cx + 24, cy - 15),
        Offset(cx + 10, cy - 11),
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, cy + 16), width: 22, height: 12),
        math.pi,
        math.pi,
        false,
        facePaint,
      );
    } else {
      // Lengan rileks (mengacu bagian bawah foto 1)
      canvas.drawLine(
        Offset(cx - 58, cy + 4),
        Offset(cx - 72, cy + 28),
        limbPaint,
      );
      canvas.drawLine(
        Offset(cx + 58, cy + 4),
        Offset(cx + 30, cy + 16),
        limbPaint,
      );

      // Mata tersenyum (^) & senyum ceria
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx - 16, cy - 4), width: 14, height: 10),
        math.pi,
        math.pi,
        false,
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + 16, cy - 4), width: 14, height: 10),
        math.pi,
        math.pi,
        false,
        facePaint,
      );
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, cy + 8), width: 22, height: 14),
        0.15 * math.pi,
        0.7 * math.pi,
        false,
        facePaint,
      );

      // Bunga/aksen kecil di sekitar otak rileks
      canvas.drawCircle(Offset(cx - 46, cy - 46), 9, Paint()..color = pink);
      canvas.drawCircle(
        Offset(cx - 46, cy - 46),
        3.5,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + 76, cy - 18),
        6,
        Paint()..color = pink.withValues(alpha: 0.75),
      );
      canvas.drawCircle(
        Offset(cx - 80, cy + 12),
        5,
        Paint()..color = pink.withValues(alpha: 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BrainMoodPainter oldDelegate) =>
      oldDelegate.isStressed != isStressed ||
      oldDelegate.pink != pink ||
      oldDelegate.pinkSoft != pinkSoft ||
      oldDelegate.navy != navy;
}
