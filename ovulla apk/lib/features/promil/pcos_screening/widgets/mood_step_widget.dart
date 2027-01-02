import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

class MoodSwingStepWidget extends StatelessWidget {
  final PcosStepConfig base;

  const MoodSwingStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pinkAccent = Color(0xFFFD36AB);

  // Gradasi warna bunga dari soft (normal/ringan) ke pekat (ekstrem)
  static const List<Color> _flowerShades = [
    Color(0xFFFFD6EE), // paling soft (normal)
    Color(0xFFFFA8DC), // soft-medium
    Color(0xFFFF72C6), // medium
    Color(0xFFFD36AB), // pekat (high)
    Color(0xFFC8147E), // paling pekat (extreme)
  ];

  int _selectedIndex(List options) {
    final idx = options.indexWhere((o) => o.score == base.selectedScore);
    return idx >= 0 ? idx : 0;
  }

  /// Menentukan apakah urutan opsi di `base.question.options` dimulai dari
  /// Extreme -> Normal (seperti di screenshot) atau Normal -> Extreme.
  bool _isDescendingSeverity(List options) {
    if (options.length < 2) return false;
    final first = options.first.label.toLowerCase();
    final last = options.last.label.toLowerCase();
    final firstIsSevere =
        first.contains('extreme') ||
        first.contains('ekstrem') ||
        first.contains('berat') ||
        first.contains('tinggi');
    final lastIsMild =
        last.contains('normal') ||
        last.contains('ringan') ||
        last.contains('rendah');
    if (firstIsSevere && lastIsMild) return true;
    return options.first.score > options.last.score;
  }

  double _normalizedSeverity(int index, int total, bool descending) {
    if (total <= 1) return 0.5;
    final raw = index / (total - 1);
    return descending ? (1.0 - raw) : raw;
  }

  Color _colorForSeverity(double severity) {
    final mapped = (severity * (_flowerShades.length - 1)).round().clamp(
      0,
      _flowerShades.length - 1,
    );
    return _flowerShades[mapped];
  }

  int _moodLevelForSeverity(double severity) {
    return (severity * 4).round().clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final options = base.question.options;
    final descending = _isDescendingSeverity(options);
    final activeIdx = _selectedIndex(options);
    final activeSeverity = _normalizedSeverity(
      activeIdx,
      options.length,
      descending,
    );
    final activeColor = _colorForSeverity(activeSeverity);
    final moodLevel = _moodLevelForSeverity(activeSeverity);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ilustrasi bunga diperbesar & adaptif
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 250, maxHeight: 220),
          child: AspectRatio(
            aspectRatio: 1.12,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: CustomPaint(
                key: ValueKey('$activeIdx-$moodLevel'),
                size: Size.infinite,
                painter: _MoodFlowerPainter(
                  petalColor: activeColor,
                  moodLevel: moodLevel,
                  navy: _navy,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Pilihan jejer ke samping warna navy; yang dipilih jadi card rounded warna pink
        Row(
          children: List.generate(options.length, (i) {
            final opt = options[i];
            final selected = base.selectedScore == opt.score;
            final shortLabel = opt.label.split(' (').first;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: i == options.length - 1 ? 0 : 8,
                ),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    base.onSelect(opt.score);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 6,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? _pinkAccent : _navy,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? _pinkAccent : _navy,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      shortLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _MoodFlowerPainter extends CustomPainter {
  final Color petalColor;
  final int moodLevel; // 0 (ceria) .. 2 (datar) .. 4 (ekstrem/nangis)
  final Color navy;

  const _MoodFlowerPainter({
    required this.petalColor,
    required this.moodLevel,
    required this.navy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final orbitRadius = s * 0.255;
    final petalRadius = s * 0.195;

    // 5 kelopak bunga melingkar
    for (int i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + (i * 2 * math.pi / 5);
      final px = cx + orbitRadius * math.cos(angle);
      final py = cy + orbitRadius * math.sin(angle);
      canvas.drawCircle(
        Offset(px, py),
        petalRadius,
        Paint()..color = petalColor,
      );
    }

    // Pusat lembut
    canvas.drawCircle(
      Offset(cx, cy),
      s * 0.225,
      Paint()..color = petalColor.withValues(alpha: 0.92),
    );

    // Pipi blush tipis
    final blushPaint = Paint()
      ..color = const Color(0xFFFF5CA8).withValues(alpha: 0.45);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - s * 0.175, cy + s * 0.04),
        width: s * 0.105,
        height: s * 0.065,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + s * 0.175, cy + s * 0.04),
        width: s * 0.105,
        height: s * 0.065,
      ),
      blushPaint,
    );

    // Mata
    final eyePaint = Paint()..color = navy;
    if (moodLevel == 0) {
      final eyeStroke = Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx - s * 0.105, cy - s * 0.03),
          width: s * 0.09,
          height: s * 0.072,
        ),
        math.pi,
        math.pi,
        false,
        eyeStroke,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx + s * 0.105, cy - s * 0.03),
          width: s * 0.09,
          height: s * 0.072,
        ),
        math.pi,
        math.pi,
        false,
        eyeStroke,
      );
    } else {
      canvas.drawCircle(
        Offset(cx - s * 0.105, cy - s * 0.03),
        s * 0.032,
        eyePaint,
      );
      canvas.drawCircle(
        Offset(cx + s * 0.105, cy - s * 0.03),
        s * 0.032,
        eyePaint,
      );
    }

    // Mulut sesuai moodLevel
    final mouthStroke = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.024
      ..strokeCap = StrokeCap.round;

    if (moodLevel <= 1) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.072),
          width: s * 0.145,
          height: s * 0.096,
        ),
        0.12 * math.pi,
        0.76 * math.pi,
        false,
        mouthStroke,
      );
    } else if (moodLevel == 2) {
      canvas.drawLine(
        Offset(cx - s * 0.065, cy + s * 0.088),
        Offset(cx + s * 0.065, cy + s * 0.088),
        mouthStroke,
      );
    } else if (moodLevel == 3) {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.12),
          width: s * 0.145,
          height: s * 0.088,
        ),
        math.pi * 1.12,
        math.pi * 0.76,
        false,
        mouthStroke,
      );
    } else {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy + s * 0.112),
          width: s * 0.16,
          height: s * 0.112,
        ),
        Paint()..color = navy,
      );
      canvas.drawCircle(
        Offset(cx + s * 0.17, cy + s * 0.04),
        s * 0.028,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MoodFlowerPainter oldDelegate) =>
      oldDelegate.petalColor != petalColor ||
      oldDelegate.moodLevel != moodLevel ||
      oldDelegate.navy != navy;
}
