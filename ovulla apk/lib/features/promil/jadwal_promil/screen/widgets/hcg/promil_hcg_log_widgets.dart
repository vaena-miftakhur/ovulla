import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_palette.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/promil_strip_scanner.dart';

class PromilHcgCycleStepper extends StatelessWidget {
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final bool isCurrentCycle;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const PromilHcgCycleStepper({
    super.key,
    required this.cycleStart,
    required this.cycleEnd,
    required this.isCurrentCycle,
    required this.canGoPrevious,
    required this.canGoNext,
    required this.onPrevious,
    required this.onNext,
  });

  String _formatRangeLabel() {
    final startLabel = PromilHcgPalette.formatShortDate(cycleStart);
    final endLabel = isCurrentCycle
        ? 'Hari ini'
        : PromilHcgPalette.formatShortDate(cycleEnd);
    return '$startLabel—$endLabel';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(minWidth: 240, maxWidth: 340),
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: PromilHcgPalette.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            _CycleArrowButton(
              icon: Icons.chevron_left_rounded,
              enabled: canGoPrevious,
              onTap: onPrevious,
            ),
            Expanded(
              child: Text(
                _formatRangeLabel(),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PromilHcgPalette.font(
                  14.5,
                  FontWeight.w600,
                  color: const Color(0xFF4B5563),
                ),
              ),
            ),
            _CycleArrowButton(
              icon: Icons.chevron_right_rounded,
              enabled: canGoNext,
              onTap: onNext,
            ),
          ],
        ),
      ),
    );
  }
}

class _CycleArrowButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _CycleArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        width: 34,
        height: 34,
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? const Color(0xFF6B7280)
              : const Color(0xFF9CA3AF).withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class PromilHcgEmptyCard extends StatelessWidget {
  final VoidCallback onOpenScanner;

  const PromilHcgEmptyCard({super.key, required this.onOpenScanner});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          // Badge menumpuk di tepi atas card
          padding: const EdgeInsets.only(top: 45),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2B4C7E), Color(0xFF12294F), Color(0xFF011837)],
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Posisikan strip tes hCG sejajar dengan frame kamera memanjang.',
                  textAlign: TextAlign.center,
                  style: PromilHcgPalette.font(
                    12.5,
                    FontWeight.w700,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: onOpenScanner,
                  borderRadius: BorderRadius.circular(18),
                  child: CustomPaint(
                    painter: const _DashedBoxPainter(color: Colors.white),
                    child: SizedBox(
                      width: double.infinity,
                      height: 148,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const _TestPackIcon(size: 52, color: Colors.white),
                          const SizedBox(height: 6),
                          Text(
                            'Ketuk untuk scan hasil tes hCG',
                            textAlign: TextAlign.center,
                            style: PromilHcgPalette.font(
                              13,
                              FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const _ScanBadge(),
      ],
    );
  }
}

/// Kotak garis putus-putus bersudut membulat.
class _DashedBoxPainter extends CustomPainter {
  final Color color;

  const _DashedBoxPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final box = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(18),
        ),
      );

    for (final metric in box.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 13) {
        canvas.drawPath(metric.extractPath(d, d + 7), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBoxPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Badge berbingkai emas.
class _ScanBadge extends StatelessWidget {
  const _ScanBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 91,
      child: CustomPaint(
        painter: const _GoldBadgePainter(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 32),
          child: FittedBox(
            child: Text(
              'Scan hasil tes',
              style: PromilHcgPalette.font(
                18,
                FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Plakat navy berbingkai emas.
class _GoldBadgePainter extends CustomPainter {
  const _GoldBadgePainter();

  /// Lekuk seperempat bingkai. dx: 0 ujung samping .. 1 tengah,
  /// dy: tinggi dari garis tengah (1 = puncak).
  static const List<Offset> _quarter = [
    Offset(0.000, 0.088), Offset(0.001, 0.088), Offset(0.003, 0.137),
    Offset(0.006, 0.137), Offset(0.010, 0.161), Offset(0.016, 0.220),
    Offset(0.023, 0.237), Offset(0.031, 0.276), Offset(0.041, 0.312),
    Offset(0.051, 0.353), Offset(0.063, 0.376), Offset(0.076, 0.410),
    Offset(0.090, 0.447), Offset(0.106, 0.473), Offset(0.122, 0.500),
    Offset(0.140, 0.522), Offset(0.159, 0.539), Offset(0.179, 0.557),
    Offset(0.199, 0.571), Offset(0.221, 0.594), Offset(0.244, 0.655),
    Offset(0.268, 0.724), Offset(0.293, 0.782), Offset(0.319, 0.812),
    Offset(0.345, 0.841), Offset(0.373, 0.859), Offset(0.401, 0.876),
    Offset(0.430, 0.884), Offset(0.459, 0.884), Offset(0.490, 0.882),
    Offset(0.521, 0.880), Offset(0.552, 0.878), Offset(0.585, 0.863),
    Offset(0.617, 0.851), Offset(0.651, 0.835), Offset(0.684, 0.827),
    Offset(0.718, 0.814), Offset(0.753, 0.798), Offset(0.787, 0.796),
    Offset(0.822, 0.798), Offset(0.858, 0.827), Offset(0.893, 0.855),
    Offset(0.929, 0.902), Offset(0.964, 0.978), Offset(1.000, 0.996),
  ];

  Path _shape(Size size) {
    final hw = size.width / 2;
    final hh = size.height / 2;
    Offset at(Offset p, bool right, bool bottom) => Offset(
      right ? size.width - p.dx * hw : p.dx * hw,
      bottom ? hh + p.dy * hh : hh - p.dy * hh,
    );

    // Searah jarum jam mulai dari ujung kiri
    return Path()..addPolygon([
      for (final p in _quarter) at(p, false, false),
      for (final p in _quarter.reversed) at(p, true, false),
      for (final p in _quarter) at(p, true, true),
      for (final p in _quarter.reversed) at(p, false, true),
    ], true);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(4, 4);
    final inner = Size(size.width - 8, size.height - 8);
    final shape = _shape(inner);

    canvas.drawShadow(shape, const Color(0xFF000814), 4, false);
    canvas.drawPath(shape, Paint()..color = const Color(0xFF1B3A6B));

    // Kilau biru di sisi dalam bingkai
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(
      shape,
      Paint()
        ..color = const Color(0xFF3F6CB0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeJoin = StrokeJoin.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF9C6B12),
            Color(0xFFFFE9A0),
            Color(0xFFC9951F),
            Color(0xFFFFF3BD),
            Color(0xFF9C6B12),
          ],
        ).createShader(Offset.zero & inner),
    );
  }

  @override
  bool shouldRepaint(_GoldBadgePainter oldDelegate) => false;
}

class PromilHcgLogCard extends StatelessWidget {
  final HcgTestLog log;

  const PromilHcgLogCard({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    final isPositive = log.result == TestResultStatus.positif;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PromilHcgPalette.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 82,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PromilHcgPalette.formatShortDate(log.dateTime),
                  style: PromilHcgPalette.font(12.5, FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  log.timeLabel,
                  style: PromilHcgPalette.font(
                    11,
                    FontWeight.w600,
                    color: PromilHcgPalette.mutedGrey,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: PromilHcgPalette.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: PromilHcgPalette.cardBorder),
              ),
              child: log.imagePath != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.file(
                        File(log.imagePath!),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Center(
                      child: Text(
                        'Strip hCG',
                        style: PromilHcgPalette.font(
                          11,
                          FontWeight.w600,
                          color: PromilHcgPalette.mutedGrey,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            log.result.label,
            style: PromilHcgPalette.font(
              12.5,
              FontWeight.w800,
              color: isPositive
                  ? PromilHcgPalette.positiveGreen
                  : PromilHcgPalette.peakPink,
            ),
          ),
        ],
      ),
    );
  }
}

class _TestPackIcon extends StatelessWidget {
  final double size;
  final Color color;

  const _TestPackIcon({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TestPackPainter(color: color)),
    );
  }
}

class _TestPackPainter extends CustomPainter {
  final Color color;
  const _TestPackPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.055).clamp(1.6, 3.0);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.76, h * 0.32),
        Radius.circular(h * 0.16),
      ),
      stroke,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.34, w * 0.22, h * 0.32),
        Radius.circular(h * 0.14),
      ),
      Paint()..color = color.withValues(alpha: 0.18),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.41, w * 0.34, h * 0.18),
        Radius.circular(h * 0.05),
      ),
      stroke,
    );
    final line = Paint()
      ..color = color
      ..strokeWidth = (w * 0.05).clamp(1.5, 2.6)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.55, h * 0.45),
      Offset(w * 0.55, h * 0.55),
      line,
    );
    canvas.drawLine(
      Offset(w * 0.67, h * 0.45),
      Offset(w * 0.67, h * 0.55),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant _TestPackPainter oldDelegate) =>
      oldDelegate.color != color;
}

class HcgStripCameraPage extends StatelessWidget {
  const HcgStripCameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PromilStripScanner(
      title: 'Scan Tes hCG',
      stripLabel: 'hCG',
    );
  }
}