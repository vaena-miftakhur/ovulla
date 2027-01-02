import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class StresStepWidget extends StatelessWidget {
  final SpermaStepConfig base;
  const StresStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);

  // Penjelasan singkat untuk level 1 sampai 10
  static const List<({String title, String desc})> _levelInfo = [
    (title: 'Sangat tenang', desc: 'Pikiran rileks, hampir tidak ada beban.'),
    (title: 'Tenang', desc: 'Ada hal kecil dipikirkan, tapi tidak mengganggu.'),
    (title: 'Stres ringan', desc: 'Sesekali kepikiran, masih mudah diatasi.'),
    (title: 'Agak tegang', desc: 'Mulai terasa, tapi aktivitas tetap lancar.'),
    (title: 'Stres sedang', desc: 'Cukup sering kepikiran dan mulai cepat lelah.'),
    (title: 'Mulai terganggu', desc: 'Fokus atau tidur mulai terpengaruh.'),
    (title: 'Stres tinggi', desc: 'Mudah kesal, sulit rileks, tidur terganggu.'),
    (title: 'Sangat tertekan', desc: 'Sulit fokus dan badan sering terasa tegang.'),
    (title: 'Berat', desc: 'Kewalahan, aktivitas harian banyak terganggu.'),
    (
      title: 'Sangat berat',
      desc: 'Sulit menjalani hari. Sebaiknya bicara dengan tenaga profesional.',
    ),
  ];

  double _currentValue() {
    final min = base.question.minValue;
    final max = base.question.maxValue;
    final raw = (base.value ?? 5).clamp(min, max);
    return raw.roundToDouble().clamp(1.0, 10.0);
  }

  Color _stressColor(double t) {
    if (t < 0.5) {
      return Color.lerp(
        const Color(0xFF2EA77F),
        const Color(0xFFF0A22E),
        t * 2,
      )!;
    }
    return Color.lerp(
      const Color(0xFFF0A22E),
      const Color(0xFFE52525),
      (t - 0.5) * 2,
    )!;
  }

  void _updateLevel(double level) {
    final clamped = level.round().clamp(1, 10).toDouble();
    HapticFeedback.selectionClick();
    base.onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final min = base.question.minValue;
    final max = base.question.maxValue;
    final val = _currentValue();
    final level = val.round();
    final t = ((level - 1) / 9.0).clamp(0.0, 1.0);
    final accentColor = _stressColor(t);
    final info = _levelInfo[(level - 1).clamp(0, 9)];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$level',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 44,
            fontWeight: FontWeight.w800,
            color: _navy,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onHorizontalDragUpdate: (details) {
            final next = val + details.delta.dx * 0.06;
            _updateLevel(next);
          },
          child: SizedBox(
            width: 170,
            height: 170,
            child: CustomPaint(
              painter: _StressPuffballPainter(
                stressT: t,
                bodyColor: accentColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Penjelasan level yang sedang dipilih
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: ConstrainedBox(
            key: ValueKey(level),
            // Tinggi minimum tetap supaya layout tidak loncat saat digeser
            constraints: const BoxConstraints(minHeight: 58),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    info.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    info.desc,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _navy.withValues(alpha: 0.72),
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(10, (index) {
            final dotLevel = index + 1;
            final isSelected = dotLevel == level;
            final isPassed = dotLevel <= level;
            final dotT = (dotLevel - 1) / 9.0;
            final dotColor = _stressColor(dotT);

            return GestureDetector(
              onTap: () => _updateLevel(dotLevel.toDouble()),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: isSelected ? 18 : 11,
                      height: isSelected ? 18 : 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isPassed
                            ? dotColor
                            : _navy.withValues(alpha: 0.14),
                        border: isSelected
                            ? Border.all(color: _navy, width: 2.2)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$dotLevel',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isSelected
                            ? _navy
                            : _navy.withValues(alpha: 0.45),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: accentColor,
            inactiveTrackColor: _navy.withValues(alpha: 0.12),
            thumbColor: _navy,
            overlayColor: _navy.withValues(alpha: 0.12),
            trackHeight: 6,
          ),
          child: Slider(
            min: min.clamp(1.0, 10.0),
            max: max.clamp(1.0, 10.0),
            divisions: 9,
            value: val,
            onChanged: (v) => _updateLevel(v),
          ),
        ),
      ],
    );
  }
}

class _StressPuffballPainter extends CustomPainter {
  final double stressT;
  final Color bodyColor;

  const _StressPuffballPainter({
    required this.stressT,
    required this.bodyColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 4);
    final baseRadius = size.width * 0.34;

    // Bayangan lembut di bawah
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + baseRadius + 14),
        width: baseRadius * 1.55,
        height: 18,
      ),
      Paint()..color = const Color(0xFF011837).withValues(alpha: 0.10),
    );

    // Badan bola utama
    final bodyRect = Rect.fromCircle(center: center, radius: baseRadius);
    canvas.drawCircle(
      center,
      baseRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.38),
          radius: 0.95,
          colors: [
            Color.lerp(bodyColor, Colors.white, 0.30)!,
            bodyColor,
            Color.lerp(bodyColor, const Color(0xFF1F1624), 0.35)!,
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(bodyRect),
    );

    // Mata putih (sedikit melebar saat tertekan)
    final eyeOffsetX = baseRadius * 0.36;
    final eyeY = center.dy - baseRadius * 0.08;
    final eyeRadius = baseRadius * (0.22 + stressT * 0.04);

    final leftEyeCenter = Offset(center.dx - eyeOffsetX, eyeY);
    final rightEyeCenter = Offset(center.dx + eyeOffsetX, eyeY);

    final scleraPaint = Paint()..color = const Color(0xFFFFF8F7);
    canvas.drawCircle(leftEyeCenter, eyeRadius, scleraPaint);
    canvas.drawCircle(rightEyeCenter, eyeRadius, scleraPaint);

    // Pupil mengecil & agak gelisah saat stres tinggi
    final pupilRadius = eyeRadius * (0.54 - stressT * 0.22);
    final pupilJitterY = (stressT - 0.5) * 3.0;
    final pupilPaint = Paint()..color = const Color(0xFF161822);

    canvas.drawCircle(
      Offset(leftEyeCenter.dx + 1.0, leftEyeCenter.dy + pupilJitterY),
      pupilRadius,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(rightEyeCenter.dx - 1.0, rightEyeCenter.dy - pupilJitterY * 0.6),
      pupilRadius,
      pupilPaint,
    );

    // Kilau mata
    final glintPaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(leftEyeCenter.dx - 2.0, leftEyeCenter.dy - 3.5),
      pupilRadius * 0.32,
      glintPaint,
    );
    canvas.drawCircle(
      Offset(rightEyeCenter.dx - 3.0, rightEyeCenter.dy - 3.5),
      pupilRadius * 0.32,
      glintPaint,
    );

    // Alis cemas/khawatir (naik di sisi dalam / tengah)
    final browPaint = Paint()
      ..color = const Color(0xFF1D1D2B)
      ..strokeWidth = 3.8 + stressT * 1.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final browLift = 3.0 + stressT * 7.5;
    final browBaseY = eyeY - eyeRadius - 4;

    final leftBrow = Path()
      ..moveTo(leftEyeCenter.dx - 13, browBaseY + 2)
      ..quadraticBezierTo(
        leftEyeCenter.dx,
        browBaseY - browLift * 0.5,
        leftEyeCenter.dx + 13,
        browBaseY - browLift,
      );
    final rightBrow = Path()
      ..moveTo(rightEyeCenter.dx + 13, browBaseY + 2)
      ..quadraticBezierTo(
        rightEyeCenter.dx,
        browBaseY - browLift * 0.5,
        rightEyeCenter.dx - 13,
        browBaseY - browLift,
      );
    canvas.drawPath(leftBrow, browPaint);
    canvas.drawPath(rightBrow, browPaint);

    // Mulut: senyum tenang -> datar -> bergelombang cemas (bukan gigi marah)
    final mouthY = center.dy + baseRadius * 0.46;
    final mouthWidth = baseRadius * (0.34 + stressT * 0.14);
    final mouthPath = Path();

    if (stressT < 0.28) {
      final smile = (0.28 - stressT) * 24;
      mouthPath.moveTo(center.dx - mouthWidth, mouthY - 2);
      mouthPath.quadraticBezierTo(
        center.dx,
        mouthY + smile,
        center.dx + mouthWidth,
        mouthY - 2,
      );
    } else {
      final waveAmp = 2.0 + (stressT - 0.28) * 7.5;
      const segments = 6;
      final step = (mouthWidth * 2) / segments;
      mouthPath.moveTo(center.dx - mouthWidth, mouthY);
      for (int i = 0; i < segments; i++) {
        final xMid = center.dx - mouthWidth + (i + 0.5) * step;
        final xEnd = center.dx - mouthWidth + (i + 1) * step;
        final yCtrl = mouthY + (i.isEven ? -waveAmp : waveAmp);
        mouthPath.quadraticBezierTo(xMid, yCtrl, xEnd, mouthY);
      }
    }

    canvas.drawPath(
      mouthPath,
      Paint()
        ..color = const Color(0xFF1D1D2B)
        ..strokeWidth = 3.3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Tetes keringat stres (muncul bertahap mulai level ~5 ke atas)
    if (stressT > 0.42) {
      final sweatAlpha = ((stressT - 0.42) / 0.58).clamp(0.0, 1.0);
      final sweatCenter = Offset(
        center.dx + baseRadius * 0.78,
        center.dy - baseRadius * 0.34,
      );
      final dropPath = Path()
        ..moveTo(sweatCenter.dx, sweatCenter.dy - 12)
        ..quadraticBezierTo(
          sweatCenter.dx + 8,
          sweatCenter.dy + 2,
          sweatCenter.dx,
          sweatCenter.dy + 8,
        )
        ..quadraticBezierTo(
          sweatCenter.dx - 8,
          sweatCenter.dy + 2,
          sweatCenter.dx,
          sweatCenter.dy - 12,
        )
        ..close();

      canvas.drawPath(
        dropPath,
        Paint()..color = const Color(0xFF56B4E9).withValues(alpha: sweatAlpha),
      );
    }
  }

  @override
  bool shouldRepaint(_StressPuffballPainter old) =>
      old.stressT != stressT || old.bodyColor != bodyColor;
}