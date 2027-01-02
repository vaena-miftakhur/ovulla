import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class MerokokStepWidget extends StatelessWidget {
  final SpermaStepConfig base;
  const MerokokStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);

  @override
  Widget build(BuildContext context) {
    final current = base.value?.round();
    final isNoSelected = current == 0;
    final isYesSelected = current == 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 156,
          height: 156,
          child: CustomPaint(
            painter: _MouthCigarettePainter(
              crossed: isNoSelected,
              navy: _navy,
              cigaretteColor: _pink,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _SegmentPill(
                label: 'Ya',
                selected: isYesSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  base.onChanged(1.0);
                },
              ),
              const SizedBox(width: 4),
              _SegmentPill(
                label: 'Tidak',
                selected: isNoSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  base.onChanged(0.0);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isNoSelected
              ? 'Tidak merokok'
              : (isYesSelected ? 'Aktif merokok' : 'Pilih salah satu'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _navy.withValues(alpha: 0.65),
          ),
        ),
      ],
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const Color _pink = MerokokStepWidget._pink;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _pink : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white.withValues(alpha: selected ? 1.0 : 0.72),
          ),
        ),
      ),
    );
  }
}

class _MouthCigarettePainter extends CustomPainter {
  final bool crossed;
  final Color navy;
  final Color cigaretteColor;

  const _MouthCigarettePainter({
    required this.crossed,
    required this.navy,
    required this.cigaretteColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.48, h * 0.56);

    final headPaint = Paint()
      ..color = navy
      ..style = PaintingStyle.fill;

    // 1. Kepala & bahu profil (navy #011837)
    canvas.drawCircle(Offset(center.dx - 6, center.dy - 14), 38, headPaint);

    final shoulderPath = Path()
      ..moveTo(center.dx - 48, center.dy + 48)
      ..quadraticBezierTo(
        center.dx - 6,
        center.dy + 18,
        center.dx + 34,
        center.dy + 48,
      )
      ..close();
    canvas.drawPath(shoulderPath, headPaint);

    // Mata putih agar kontras di atas navy
    canvas.drawCircle(
      Offset(center.dx + 12, center.dy - 19),
      3.8,
      Paint()..color = Colors.white,
    );

    // 2. Rokok di bibir (pink #FD36AB)
    final cigRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(center.dx + 14, center.dy - 1, 44, 12),
      const Radius.circular(4),
    );
    canvas.drawRRect(cigRect, Paint()..color = cigaretteColor);

    // Pembatas filter rokok
    canvas.drawLine(
      Offset(center.dx + 26, center.dy - 0.5),
      Offset(center.dx + 26, center.dy + 10.5),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = 2.2,
    );

    // Asap tipis melengkung di ujung rokok
    final smokePath = Path()
      ..moveTo(center.dx + 61, center.dy + 1)
      ..quadraticBezierTo(
        center.dx + 70,
        center.dy - 12,
        center.dx + 61,
        center.dy - 24,
      )
      ..quadraticBezierTo(
        center.dx + 54,
        center.dy - 34,
        center.dx + 64,
        center.dy - 44,
      );
    canvas.drawPath(
      smokePath,
      Paint()
        ..color = cigaretteColor.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );

    // 3. Tanda warning lingkaran + garis coret miring saat memilih "Tidak"
    if (crossed) {
      final radius = math.min(w, h) * 0.43;
      final banCenter = Offset(w * 0.5, h * 0.52);

      canvas.drawCircle(
        banCenter,
        radius,
        Paint()
          ..color = navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5,
      );

      final offset = radius * math.cos(math.pi / 4);
      canvas.drawLine(
        Offset(banCenter.dx - offset, banCenter.dy - offset),
        Offset(banCenter.dx + offset, banCenter.dy + offset),
        Paint()
          ..color = navy
          ..strokeWidth = 6.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MouthCigarettePainter oldDelegate) =>
      oldDelegate.crossed != crossed ||
      oldDelegate.navy != navy ||
      oldDelegate.cigaretteColor != cigaretteColor;
}
