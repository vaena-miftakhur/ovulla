import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

class InsomniaStepWidget extends StatelessWidget {
  final PcosStepConfig base;

  const InsomniaStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _softPink = Color(0xFFFFA8DC);

  @override
  Widget build(BuildContext context) {
    final hasSelection = base.selectedScore != null;
    final isInsomnia = base.selectedScore == 1;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Ilustrasi kasur dari atas + bantal berwajah
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300, maxHeight: 250),
          child: AspectRatio(
            aspectRatio: 1.2,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: CustomPaint(
                key: ValueKey('${hasSelection}_$isInsomnia'),
                size: Size.infinite,
                painter: _BedPainter(
                  isInsomnia: hasSelection && isInsomnia,
                  navy: _navy,
                  pink: _pink,
                  softPink: _softPink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Segmented toggle (navy + indikator pink saat dipilih)
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: _navy,
            borderRadius: BorderRadius.circular(999),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final halfWidth = constraints.maxWidth / 2;
              final activeIndex = !hasSelection ? -1 : (isInsomnia ? 1 : 0);

              return SizedBox(
                height: 48,
                child: Stack(
                  children: [
                    if (activeIndex >= 0)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        left: activeIndex == 0 ? 0 : halfWidth,
                        top: 0,
                        bottom: 0,
                        width: halfWidth,
                        child: Container(
                          decoration: BoxDecoration(
                            color: _pink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: _SegmentOption(
                            label: 'Tidak',
                            selected: hasSelection && !isInsomnia,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              base.onSelect(0);
                            },
                          ),
                        ),
                        Expanded(
                          child: _SegmentOption(
                            label: 'Ya',
                            selected: hasSelection && isInsomnia,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              base.onSelect(1);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SegmentOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Kasur tampak atas: papan kepala pink bergelombang, selimut lavender,
/// satu bantal motif zigzag berwajah, dan penutup mata berenda.
/// Tidur  -> penutup mata terpasang + senyum manis + zzz.
/// Insomnia -> penutup mata terangkat, mata bulat berkilau + jam 03.00.
class _BedPainter extends CustomPainter {
  final bool isInsomnia;
  final Color navy;
  final Color pink;
  final Color softPink;

  const _BedPainter({
    required this.isInsomnia,
    required this.navy,
    required this.pink,
    required this.softPink,
  });

  static const Color _lightPink = Color(0xFFF9B8D3);
  static const Color _ruffle = Color(0xFFF4A9CC);
  static const Color _blush = Color(0xFFFF8FBF);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Karpet
    final rug = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.03, h * 0.09, w * 0.94, h * 0.88),
      const Radius.circular(18),
    );
    canvas.drawRRect(rug, _fill(const Color(0xFFD7E3F5)));
    canvas.drawRRect(rug, _stroke(navy.withValues(alpha: 0.2), 1.6));

    // 2. Papan kepala bergelombang
    final bedL = w * 0.2;
    final bedR = w * 0.8;
    final bedTop = h * 0.15;
    final bedBottom = h * 0.9;
    final bumpW = (bedR - bedL + 8) / 5;
    for (var i = 0; i < 5; i++) {
      final bump = RRect.fromRectAndRadius(
        Rect.fromLTWH(bedL - 4 + i * bumpW, h * 0.03, bumpW + 1, h * 0.26),
        Radius.circular(bumpW * 0.5),
      );
      canvas.drawRRect(bump, _fill(const Color(0xFFFFC7DD)));
      canvas.drawRRect(bump, _stroke(navy.withValues(alpha: 0.55), 1.8));
    }

    // 3. Kaki ranjang kayu
    for (final x in [bedL + 6, bedR - 20]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, bedBottom - 3, 14, 10),
        const Radius.circular(3),
      );
      canvas.drawRRect(leg, _fill(const Color(0xFFB9774A)));
      canvas.drawRRect(leg, _stroke(navy.withValues(alpha: 0.55), 1.6));
    }

    // 4. Kasur + selimut
    final mattress = RRect.fromRectAndRadius(
      Rect.fromLTRB(bedL, bedTop, bedR, bedBottom),
      const Radius.circular(10),
    );
    canvas.drawRRect(mattress, _fill(const Color(0xFFF4F1FA)));
    canvas.drawRRect(mattress, _stroke(navy.withValues(alpha: 0.55), 1.8));

    final duvetTop = h * 0.5;
    final duvet = RRect.fromRectAndRadius(
      Rect.fromLTRB(bedL - 2, duvetTop, bedR + 2, bedBottom),
      const Radius.circular(14),
    );
    canvas.drawRRect(duvet, _fill(const Color(0xFFE3DBF6)));
    // Lipatan atas selimut
    final fold = RRect.fromRectAndRadius(
      Rect.fromLTRB(bedL - 2, duvetTop, bedR + 2, duvetTop + h * 0.075),
      const Radius.circular(12),
    );
    canvas.drawRRect(fold, _fill(const Color(0xFFEFEAFB)));
    canvas.drawRRect(duvet, _stroke(navy.withValues(alpha: 0.55), 1.8));
    canvas.drawLine(
      Offset(bedL, duvetTop + h * 0.075),
      Offset(bedR, duvetTop + h * 0.075),
      _stroke(navy.withValues(alpha: 0.25), 1.4),
    );
    // Kerutan lembut
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.8),
        width: w * 0.46,
        height: h * 0.14,
      ),
      0.15 * math.pi,
      0.7 * math.pi,
      false,
      _stroke(const Color(0xFFB9ABDC), 1.8),
    );

    // 5. Bantal zigzag (puffy) berwajah
    final pw = w * 0.37;
    final pc = Offset(w * 0.5, h * 0.35);
    // Bantal memanjang ke samping (lebar : tinggi ≈ 1,6 : 1)
    final halfW = pw * 0.72;
    final halfH = pw * 0.45;
    final l = pc.dx - halfW;
    final r = pc.dx + halfW;
    final t = pc.dy - halfH;
    final b = pc.dy + halfH;
    const bulge = 5.0;
    final pillow = Path()
      ..moveTo(l + 3, t + 3)
      ..quadraticBezierTo(pc.dx, t - bulge, r - 3, t + 3)
      ..quadraticBezierTo(r + bulge, pc.dy, r - 3, b - 3)
      ..quadraticBezierTo(pc.dx, b + bulge, l + 3, b - 3)
      ..quadraticBezierTo(l - bulge, pc.dy, l + 3, t + 3)
      ..close();

    canvas.drawPath(
      pillow.shift(const Offset(0, 4)),
      _fill(navy.withValues(alpha: 0.13)),
    );
    canvas.drawPath(pillow, _fill(Colors.white));

    canvas.save();
    canvas.clipPath(pillow);
    final stripeH = pw / 7;
    final amp = pw / 9;
    final step = halfW * 2 / 7;
    final zigzag = Paint()
      ..color = _lightPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stripeH
      ..strokeJoin = StrokeJoin.miter
      ..strokeCap = StrokeCap.butt;
    for (var y = t - amp; y < b + amp * 2; y += stripeH * 2) {
      final p = Path()..moveTo(l - step, y);
      var up = false;
      for (var x = l - step; x <= r + step; x += step) {
        p.lineTo(x, y + (up ? -amp : 0));
        up = !up;
      }
      canvas.drawPath(p, zigzag);
    }
    canvas.restore();
    canvas.drawPath(pillow, _stroke(navy.withValues(alpha: 0.6), 2));

    // 6. Wajah imut
    final eyeY = pc.dy - pw * 0.02;
    for (final dir in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(pc.dx + dir * pw * 0.3, pc.dy + pw * 0.14),
          width: pw * 0.17,
          height: pw * 0.1,
        ),
        _fill(_blush.withValues(alpha: 0.6)),
      );
    }

    if (!isInsomnia) {
      // Tidur nyenyak: penutup mata terpasang + senyum kecil
      _drawMask(canvas, Offset(pc.dx, eyeY), pw * 0.9, pw * 0.38, 0);
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(pc.dx, pc.dy + pw * 0.2),
          width: pw * 0.16,
          height: pw * 0.1,
        ),
        0.1,
        math.pi - 0.2,
        false,
        _stroke(navy, 2.2),
      );
      _drawZzz(canvas, w, h);
    } else {
      // Terjaga: mata bulat berkilau, alis khawatir, mulut kecil
      for (final dir in [-1.0, 1.0]) {
        final e = Offset(pc.dx + dir * pw * 0.2, eyeY);
        canvas.drawOval(
          Rect.fromCenter(center: e, width: pw * 0.17, height: pw * 0.23),
          _fill(navy),
        );
        canvas.drawCircle(
          e.translate(-pw * 0.03, -pw * 0.055),
          pw * 0.045,
          _fill(Colors.white),
        );
        canvas.drawCircle(
          e.translate(pw * 0.03, pw * 0.04),
          pw * 0.02,
          _fill(Colors.white),
        );
        canvas.drawLine(
          Offset(pc.dx + dir * pw * 0.1, eyeY - pw * 0.22),
          Offset(pc.dx + dir * pw * 0.3, eyeY - pw * 0.16),
          _stroke(navy, 2.2),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(pc.dx, pc.dy + pw * 0.2),
          width: pw * 0.08,
          height: pw * 0.09,
        ),
        _fill(navy.withValues(alpha: 0.85)),
      );

      // Tetes keringat
      final d = Offset(r + 9, t + pw * 0.2);
      final drop = Path()
        ..moveTo(d.dx, d.dy - 9)
        ..cubicTo(d.dx + 7, d.dy, d.dx + 5, d.dy + 7, d.dx, d.dy + 7)
        ..cubicTo(d.dx - 5, d.dy + 7, d.dx - 7, d.dy, d.dx, d.dy - 9)
        ..close();
      canvas.drawPath(drop, _fill(const Color(0xFF8EC9F5)));
      canvas.drawPath(drop, _stroke(navy.withValues(alpha: 0.6), 1.4));

      // Penutup mata terangkat di atas bantal
      _drawMask(
        canvas,
        Offset(pc.dx + pw * 0.04, t - pw * 0.05),
        pw * 0.9,
        pw * 0.38,
        -0.12,
      );
      _drawClock0300(canvas, Offset(w * 0.5, h * 0.72));
    }
  }

  /// Penutup mata berenda dengan motif hati kecil (gaya stiker).
  void _drawMask(Canvas canvas, Offset c, double mw, double mh, double angle) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    final rx = mw / 2;
    final ry = mh / 2;

    // Tali karet
    for (final dir in [-1.0, 1.0]) {
      final nub = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(dir * (rx + 6), 0),
          width: 12,
          height: ry * 0.9,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(nub, _fill(const Color(0xFFE787B8)));
      canvas.drawRRect(nub, _stroke(navy.withValues(alpha: 0.7), 1.2));
    }

    // Renda bergelombang
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: (rx + 1) * 2,
        height: (ry + 1) * 2,
      ),
      _fill(_ruffle),
    );
    const n = 26;
    for (var i = 0; i < n; i++) {
      final a = 2 * math.pi * i / n;
      final p = Offset(math.cos(a) * (rx + 2), math.sin(a) * (ry + 2));
      canvas.drawCircle(p, 4.2, _fill(_ruffle));
      canvas.drawCircle(p, 4.2, _stroke(navy.withValues(alpha: 0.65), 1));
    }

    // Bagian dalam dengan lekukan hidung
    final inner = Path.combine(
      PathOperation.difference,
      Path()..addOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: (rx - 3) * 2,
          height: (ry - 3) * 2,
        ),
      ),
      Path()..addOval(
        Rect.fromCenter(
          center: Offset(0, ry - 1),
          width: rx * 0.7,
          height: ry * 0.9,
        ),
      ),
    );
    canvas.drawPath(inner, _fill(const Color(0xFFFFE0EE)));

    canvas.save();
    canvas.clipPath(inner);
    final heart = _fill(_lightPink.withValues(alpha: 0.8));
    for (final x in [-0.6, -0.2, 0.2, 0.6]) {
      _heart(canvas, Offset(rx * x, -ry * 0.28), 2.6, heart);
    }
    for (final x in [-0.8, -0.4, 0.4, 0.8]) {
      _heart(canvas, Offset(rx * x, ry * 0.25), 2.6, heart);
    }
    canvas.restore();
    canvas.drawPath(inner, _stroke(navy.withValues(alpha: 0.85), 1.8));
    canvas.restore();
  }

  void _heart(Canvas c, Offset o, double s, Paint p) {
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + s * 0.9)
        ..cubicTo(
          o.dx - s * 1.4,
          o.dy + s * 0.1,
          o.dx - s * 0.8,
          o.dy - s * 0.9,
          o.dx,
          o.dy - s * 0.25,
        )
        ..cubicTo(
          o.dx + s * 0.8,
          o.dy - s * 0.9,
          o.dx + s * 1.4,
          o.dy + s * 0.1,
          o.dx,
          o.dy + s * 0.9,
        )
        ..close(),
      p,
    );
  }

  void _drawZzz(Canvas canvas, double w, double h) {
    final specs = [
      (Offset(w * 0.70, h * 0.25), 15.0, 0.55),
      (Offset(w * 0.77, h * 0.15), 20.0, 0.78),
      (Offset(w * 0.85, h * 0.05), 26.0, 1.0),
    ];

    for (final (pos, fontSize, alpha) in specs) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'z',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: navy.withValues(alpha: alpha),
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos);
    }
  }

  void _drawClock0300(Canvas canvas, Offset center) {
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 118, height: 44),
      const Radius.circular(999),
    );
    canvas.drawRRect(badgeRect, _fill(navy));

    final tp = TextPainter(
      text: const TextSpan(
        text: '03.00',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const clockIconRadius = 11.0;
    final totalWidth = clockIconRadius * 2 + 8 + tp.width;
    final startX = badgeRect.center.dx - totalWidth / 2;

    final clockCenter = Offset(startX + clockIconRadius, badgeRect.center.dy);
    canvas.drawCircle(clockCenter, clockIconRadius, _stroke(softPink, 2.2));
    canvas.drawLine(
      clockCenter,
      clockCenter.translate(0, -6),
      _stroke(softPink, 2.2),
    );
    canvas.drawLine(
      clockCenter,
      clockCenter.translate(5.5, 0),
      _stroke(softPink, 2.2),
    );

    tp.paint(
      canvas,
      Offset(
        startX + clockIconRadius * 2 + 8,
        badgeRect.center.dy - tp.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _BedPainter oldDelegate) =>
      oldDelegate.isInsomnia != isInsomnia ||
      oldDelegate.navy != navy ||
      oldDelegate.pink != pink ||
      oldDelegate.softPink != softPink;
}
