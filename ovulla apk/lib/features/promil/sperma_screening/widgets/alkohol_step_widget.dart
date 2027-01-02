import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class AlkoholStepWidget extends StatelessWidget {
  final SpermaStepConfig base;
  const AlkoholStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);

  @override
  Widget build(BuildContext context) {
    final selected = base.value?.round();
    final fillLevel = ((selected ?? 0).clamp(0, 3)) / 3.0;

    final levels = const [
      (lvl: 0, title: 'Level 0', desc: 'Tidak pernah mengonsumsi'),
      (lvl: 1, title: 'Level 1', desc: 'Jarang / sesekali'),
      (lvl: 2, title: 'Level 2', desc: 'Cukup sering'),
      (lvl: 3, title: 'Level 3', desc: 'Rutin / tinggi'),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Ilustrasi botol navy dengan cairan pink naik sesuai level
        SizedBox(
          width: 108,
          height: 256,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fillLevel),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, levelT, _) {
              return CustomPaint(
                painter: _AlcoholBottlePainter(
                  fillLevel: levelT,
                  navy: _navy,
                  liquidColor: _pink,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 14),
        // Daftar pilihan level 0-3 menurun
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in levels) ...[
                _AlcoholLevelCard(
                  selected: selected == item.lvl,
                  title: item.title,
                  desc: item.desc,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    base.onChanged(item.lvl.toDouble());
                  },
                ),
                if (item.lvl != 3) const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AlcoholLevelCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String desc;
  final VoidCallback onTap;

  const _AlcoholLevelCard({
    required this.selected,
    required this.title,
    required this.desc,
    required this.onTap,
  });

  static const Color _navy = AlkoholStepWidget._navy;
  static const Color _pink = AlkoholStepWidget._pink;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: selected
              ? _pink.withValues(alpha: 0.16)
              : SpermaStepPalette.pinkSoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? _pink : _pink.withValues(alpha: 0.35),
            width: selected ? 2.0 : 1.1,
          ),
        ),
        child: Row(
          children: [
            // Penanda bulatan navy di sebelah kiri teks saat terpilih
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? _navy : Colors.transparent,
                border: Border.all(
                  color: selected ? _navy : _navy.withValues(alpha: 0.35),
                  width: 2.0,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                  Text(
                    desc,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: SpermaStepPalette.slateBody,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlcoholBottlePainter extends CustomPainter {
  final double fillLevel; // 0.0 (kosong) -> 1.0 (penuh)
  final Color navy;
  final Color liquidColor;

  const _AlcoholBottlePainter({
    required this.fillLevel,
    required this.navy,
    required this.liquidColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Tutup botol (navy)
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.03, w * 0.32, h * 0.08),
      const Radius.circular(6),
    );
    canvas.drawRRect(capRect, Paint()..color = navy);

    // Siluet badan botol (leher -> bahu -> badan)
    final bottlePath = Path()
      ..moveTo(w * 0.37, h * 0.11)
      ..lineTo(w * 0.63, h * 0.11)
      ..lineTo(w * 0.63, h * 0.21)
      ..quadraticBezierTo(w * 0.88, h * 0.29, w * 0.88, h * 0.44)
      ..lineTo(w * 0.88, h * 0.89)
      ..quadraticBezierTo(w * 0.88, h * 0.96, w * 0.78, h * 0.96)
      ..lineTo(w * 0.22, h * 0.96)
      ..quadraticBezierTo(w * 0.12, h * 0.96, w * 0.12, h * 0.89)
      ..lineTo(w * 0.12, h * 0.44)
      ..quadraticBezierTo(w * 0.12, h * 0.29, w * 0.37, h * 0.21)
      ..close();

    // Isi dasar botol warna navy
    canvas.drawPath(bottlePath, Paint()..color = navy);

    // Clip ke dalam bentuk botol lalu gambar cairan pink dari bawah ke atas
    if (fillLevel > 0.005) {
      canvas.save();
      canvas.clipPath(bottlePath);

      final bottomY = h * 0.96;
      final topBottleY = h * 0.14;
      final liquidTopY =
          bottomY - (bottomY - topBottleY) * fillLevel.clamp(0.0, 1.0);

      final liquidPath = Path()..moveTo(0, bottomY);
      const waveAmp = 4.5;
      const steps = 24;
      for (int i = 0; i <= steps; i++) {
        final t = i / steps;
        final x = t * w;
        final y = liquidTopY + math.sin(t * math.pi * 2) * waveAmp;
        liquidPath.lineTo(x, y);
      }
      liquidPath.lineTo(w, bottomY);
      liquidPath.close();

      canvas.drawPath(liquidPath, Paint()..color = liquidColor);
      canvas.restore();
    }

    // Garis tepi botol navy agar tetap tegas di atas cairan pink
    canvas.drawPath(
      bottlePath,
      Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    // Highlight kilap kaca di sisi kiri botol
    canvas.drawLine(
      Offset(w * 0.23, h * 0.46),
      Offset(w * 0.23, h * 0.85),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AlcoholBottlePainter oldDelegate) =>
      oldDelegate.fillLevel != fillLevel ||
      oldDelegate.navy != navy ||
      oldDelegate.liquidColor != liquidColor;
}
