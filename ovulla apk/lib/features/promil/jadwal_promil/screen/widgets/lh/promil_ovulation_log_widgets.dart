import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_palette.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/promil_strip_scanner.dart';

class PromilCycleStepper extends StatelessWidget {
  final DateTime cycleStart;
  final DateTime cycleEnd;
  final bool isCurrentCycle;
  final bool canGoPrevious;
  final bool canGoNext;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const PromilCycleStepper({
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
    final startLabel = PromilOvulationPalette.formatShortDate(cycleStart);
    final endLabel = isCurrentCycle
        ? 'Hari ini'
        : PromilOvulationPalette.formatShortDate(cycleEnd);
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
          border: Border.all(color: PromilOvulationPalette.cardBorder),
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
                style: PromilOvulationPalette.font(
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

class PromilOvulationEmptyCard extends StatelessWidget {
  final VoidCallback onOpenScanner;

  const PromilOvulationEmptyCard({super.key, required this.onOpenScanner});

  static const Color _navy = Color(0xFF011837);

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
                colors: [Color(0xFFFFD6EB), Color(0xFFFF8CCB), Color(0xFFFF5FB4)],
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Posisikan strip tes ovulasi sejajar dengan frame kamera memanjang.',
                  textAlign: TextAlign.center,
                  style: PromilOvulationPalette.font(
                    12.5,
                    FontWeight.w700,
                    color: _navy,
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
                            'Ketuk untuk scan hasil tes ovulasi',
                            textAlign: TextAlign.center,
                            style: PromilOvulationPalette.font(
                              13,
                              FontWeight.w800,
                              color: _navy,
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
              style: PromilOvulationPalette.font(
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

/// Plakat magenta berbingkai emas.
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

    canvas.drawShadow(shape, const Color(0xFF7A0040), 4, false);
    canvas.drawPath(shape, Paint()..color = const Color(0xFFA01560));

    // Kilau pink di sisi dalam bingkai
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawPath(
      shape,
      Paint()
        ..color = const Color(0xFFF0329A)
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

class PromilOvulationLogCard extends StatelessWidget {
  final OvulationTestLog log;
  final Color levelColor;

  const PromilOvulationLogCard({
    super.key,
    required this.log,
    required this.levelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PromilOvulationPalette.cardBorder),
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
                  PromilOvulationPalette.formatShortDate(log.dateTime),
                  style: PromilOvulationPalette.font(12.5, FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  log.timeLabel,
                  style: PromilOvulationPalette.font(
                    11,
                    FontWeight.w600,
                    color: PromilOvulationPalette.mutedGrey,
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
                color: PromilOvulationPalette.surfaceSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: PromilOvulationPalette.cardBorder),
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
                        'Strip Tes',
                        style: PromilOvulationPalette.font(
                          11,
                          FontWeight.w600,
                          color: PromilOvulationPalette.mutedGrey,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            log.level.label,
            style: PromilOvulationPalette.font(
              12.5,
              FontWeight.w800,
              color: levelColor,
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

class OvulationStripCameraPage extends StatelessWidget {
  const OvulationStripCameraPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PromilStripScanner(
      title: 'Scan Tes Ovulasi',
      stripLabel: 'OVULASI',
    );
  }
}