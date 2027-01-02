import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

/// Pertanyaan riwayat trauma masa kecil. Nilai: 0 = Tidak, 1 = Ya.
class TraumaStepWidget extends StatelessWidget {
  final SpermaStepConfig base;
  const TraumaStepWidget({super.key, required this.base});

  static const String question = 'Apakah Anda memiliki trauma masa kecil?';
  static const String hint =
      'Misalnya cedera atau benturan keras di area testis saat kecil.';

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);

  void _select(int value) {
    if (base.value?.round() == value) return;
    HapticFeedback.selectionClick();
    base.onChanged(value.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final selected = base.value?.round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          hint,
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            color: SpermaStepPalette.slateBody,
          ),
        ),
        const SizedBox(height: 10),

        // Perisai: bola menghantam kalau "Ya", bersinar aman kalau "Tidak"
        SizedBox(
          width: 240,
          height: 180,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: selected == 1 ? 1 : 0),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeIn,
            builder: (context, hit, _) => TweenAnimationBuilder<double>(
              tween: Tween<double>(end: selected == 0 ? 1 : 0),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutBack,
              builder: (context, safe, _) => CustomPaint(
                painter: _ShieldPainter(
                  hit: hit,
                  safe: safe,
                  unanswered: selected == null,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Saklar geser Tidak / Ya
        LayoutBuilder(
          builder: (context, constraints) {
            final half = (constraints.maxWidth - 8) / 2;
            void fromDx(double dx) =>
                _select(dx < constraints.maxWidth / 2 ? 0 : 1);

            return GestureDetector(
              onTapDown: (d) => fromDx(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => fromDx(d.localPosition.dx),
              child: Container(
                height: 60,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _navy,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Stack(
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutCubic,
                      left: selected == 1 ? half : 0,
                      top: 0,
                      bottom: 0,
                      width: half,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: selected == null ? 0 : 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _pink,
                            borderRadius: BorderRadius.circular(26),
                            boxShadow: [
                              BoxShadow(
                                color: _pink.withValues(alpha: 0.5),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        _option('Tidak', Icons.verified_user_rounded, 0, selected),
                        _option('Ya', Icons.healing_rounded, 1, selected),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Text(
            switch (selected) {
              0 => 'Tidak ada riwayat cedera',
              1 => 'Ada riwayat cedera, sampaikan juga ke dokter',
              _ => 'Ketuk atau geser untuk menjawab',
            },
            key: ValueKey(selected),
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: selected == null ? SpermaStepPalette.slateBody : _pink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _option(String label, IconData icon, int value, int? selected) {
    final active = selected == value;
    final color = Colors.white.withValues(alpha: active ? 1 : 0.6);

    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        onTap: () => _select(value),
        excludeSemantics: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Perisai dan bola, digambar pada kanvas acuan 280 x 210.
class _ShieldPainter extends CustomPainter {
  final double hit; // 0..1, bola melayang lalu menghantam
  final double safe; // 0..1, centang dan kilau muncul
  final bool unanswered;

  const _ShieldPainter({
    required this.hit,
    required this.safe,
    required this.unanswered,
  });

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _soft = Color(0xFFFFD6EE);
  static const Color _yellow = Color(0xFFFFD84D);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _spark(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 280, size.height / 210);

    // Lingkaran latar dan bayangan
    canvas.drawCircle(const Offset(150, 100), 92, _fill(_soft.withValues(alpha: 0.5)));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 196), width: 120, height: 14),
      _fill(_navy.withValues(alpha: 0.12)),
    );

    // Perisai, bergoyang sesaat setelah kena bola
    final after = ((hit - 0.7) / 0.3).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(150, 105);
    canvas.rotate(math.sin(after * math.pi * 3) * 0.09 * (1 - after));
    canvas.translate(-150, -105);

    final shield = Path()
      ..moveTo(150, 24)
      ..quadraticBezierTo(180, 46, 214, 48)
      ..quadraticBezierTo(218, 140, 150, 186)
      ..quadraticBezierTo(82, 140, 86, 48)
      ..quadraticBezierTo(120, 46, 150, 24)
      ..close();
    canvas.drawPath(shield, _fill(_navy));
    canvas.save();
    canvas.translate(150, 105);
    canvas.scale(0.82);
    canvas.translate(-150, -105);
    final inner = Color.lerp(
      Color.lerp(_navy, Colors.white, 0.18),
      _pink,
      safe.clamp(0.0, 1.0),
    )!;
    canvas.drawPath(shield, _fill(inner));
    canvas.restore();

    if (unanswered) {
      final q = TextPainter(
        text: TextSpan(
          text: '?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 64,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      q.paint(canvas, Offset(150 - q.width / 2, 102 - q.height / 2));
    }

    // Centang aman
    if (safe > 0.05) {
      final check = Path()
        ..moveTo(120, 103)
        ..lineTo(142, 125)
        ..lineTo(182, 82);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * safe.clamp(0.0, 1.0)),
        _line(Colors.white, 13),
      );
    }

    // Retakan dan plester
    if (after > 0) {
      final crack = Path()
        ..moveTo(112, 72)
        ..lineTo(132, 92)
        ..lineTo(124, 106)
        ..lineTo(146, 126)
        ..moveTo(132, 92)
        ..lineTo(150, 86);
      canvas.drawPath(crack, _line(Colors.white.withValues(alpha: after), 3.5));

      canvas.save();
      canvas.translate(164, 118);
      canvas.rotate(-0.6);
      canvas.scale(after);
      canvas.drawRRect(
        RRect.fromLTRBR(-34, -13, 34, 13, const Radius.circular(13)),
        _fill(const Color(0xFFFFC9A3)),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(-12, -10, 12, 10, const Radius.circular(3)),
        _fill(const Color(0xFFFFE3CF)),
      );
      for (final p in const [Offset(-5, -4), Offset(5, -4), Offset(-5, 4), Offset(5, 4)]) {
        canvas.drawCircle(p, 1.6, _fill(const Color(0xFFC9805A)));
      }
      canvas.restore();
    }
    canvas.restore();

    // Bola melayang dari kiri
    if (hit > 0.02) {
      final t = (hit / 0.7).clamp(0.0, 1.0);
      final bounce = Offset(-18 * after, 40 * after * after);
      final c = Offset(
            20 + 72 * t,
            36 + 48 * t - math.sin(t * math.pi) * 22,
          ) +
          bounce;

      // Garis gerak
      if (after == 0) {
        for (var i = 0; i < 3; i++) {
          final y = c.dy - 14 + i * 12;
          canvas.drawLine(
            Offset(c.dx - 40, y - 8),
            Offset(c.dx - 24, y - 3),
            _line(_pink.withValues(alpha: 0.7), 3),
          );
        }
      }

      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(hit * math.pi * 3);
      canvas.drawCircle(Offset.zero, 18, _fill(Colors.white));
      canvas.drawCircle(Offset.zero, 18, _line(_navy, 2.5));
      canvas.drawCircle(Offset.zero, 6, _fill(_navy));
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        canvas.drawLine(
          Offset.fromDirection(a, 6),
          Offset.fromDirection(a, 17),
          _line(_navy, 2),
        );
      }
      canvas.restore();

      // Bintang benturan
      if (after > 0) {
        _spark(canvas, const Offset(92, 60), 14 * after, _yellow);
        _spark(canvas, const Offset(116, 40), 8 * after, _yellow);
      }
    }

    // Kilau saat aman
    if (safe > 0.05) {
      final s = safe.clamp(0.0, 1.2);
      _spark(canvas, const Offset(68, 60), 13 * s, _pink);
      _spark(canvas, const Offset(232, 40), 16 * s, _yellow);
      _spark(canvas, const Offset(238, 142), 10 * s, _pink);
      _spark(canvas, const Offset(64, 146), 8 * s, _yellow);
    }
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter old) =>
      old.hit != hit || old.safe != safe || old.unanswered != unanswered;
}