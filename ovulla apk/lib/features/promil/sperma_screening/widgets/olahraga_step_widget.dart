import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class OlahragaStepWidget extends StatelessWidget {
  final SpermaStepConfig base;
  const OlahragaStepWidget({super.key, required this.base});

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _pinkDeep = Color(0xFFC8147E);

  static const List<({int lvl, String title, String sub})> _items = [
    (lvl: 0, title: 'Minimal', sub: 'Jarang / tidak'),
    (lvl: 1, title: 'Ringan', sub: '1x / minggu'),
    (lvl: 2, title: 'Sedang', sub: '2–3x / minggu'),
    (lvl: 3, title: 'Rutin', sub: '4x+ / minggu'),
  ];

  void _selectLevel(int lvl) {
    HapticFeedback.selectionClick();
    base.onChanged(lvl.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final selected = (base.value?.round() ?? 0).clamp(0, 3);
    final activeItem = _items[selected];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Treadmill + alat olahraga; lampu di konsol menyala sesuai level
        SizedBox(
          width: 300,
          height: 185,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: selected.toDouble()),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, level, _) {
              return CustomPaint(
                painter: _TreadmillPainter(
                  level: level,
                  navy: _navy,
                  pink: _pink,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),

        // Track 4 level: dasar navy, isian pink. Bisa di-tap atau di-geser.
        LayoutBuilder(
          builder: (context, constraints) {
            const trackHeight = 56.0;
            const pad = 4.0;
            const thumbD = 48.0;
            final innerW = constraints.maxWidth - pad * 2;
            final stepW = innerW / 4.0;
            final thumbCenterX = (selected + 0.5) * stepW;
            final thumbLeft = thumbCenterX - thumbD / 2;
            final fillW = (thumbCenterX + thumbD / 2).clamp(thumbD, innerW);

            void updateFromDx(double localX) {
              final clampedX = localX.clamp(0.0, innerW - 0.01);
              final idx = (clampedX / stepW).floor().clamp(0, 3);
              if (idx != selected) _selectLevel(idx);
            }

            return Semantics(
              slider: true,
              label: 'Frekuensi olahraga',
              value: activeItem.title,
              child: GestureDetector(
                onTapDown: (d) => updateFromDx(d.localPosition.dx - pad),
                onHorizontalDragUpdate: (d) =>
                    updateFromDx(d.localPosition.dx - pad),
                child: Container(
                  height: trackHeight,
                  padding: const EdgeInsets.all(pad),
                  decoration: BoxDecoration(
                    color: _navy,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      // Isian pink sampai ujung thumb
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        width: fillW,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: _pink,
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      // Sekat tipis + angka tiap level
                      Row(
                        children: List.generate(4, (i) {
                          return Expanded(
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                border: i < 3
                                    ? Border(
                                        right: BorderSide(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          width: 1.5,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Text(
                                '$i',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: i == selected
                                      ? Colors.transparent
                                      : Colors.white.withValues(
                                          alpha: i < selected ? 0.85 : 0.5,
                                        ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      // Thumb bulat pink pekat dengan panah ganda
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        left: thumbLeft,
                        top: 0,
                        bottom: 0,
                        width: thumbD,
                        child: Container(
                          decoration: BoxDecoration(
                            color: _pinkDeep,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: _pinkDeep.withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.keyboard_double_arrow_right_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  activeItem.title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _navy.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$selected',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              activeItem.sub,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: _pink,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Treadmill tampak samping (navy + aksen pink) dengan kettlebell, shaker,
/// dan dumbbell. [level] 0..3 menyalakan aksen secara bertahap:
/// 1 = strip atas, 2 = strip samping, 3 = titik di deck.
class _TreadmillPainter extends CustomPainter {
  final double level;
  final Color navy;
  final Color pink;

  const _TreadmillPainter({
    required this.level,
    required this.navy,
    required this.pink,
  });

  static const Color _gray = Color(0xFFE4E7EE);
  static const Color _grayMid = Color(0xFFD3D8E3);
  static const Color _grayDark = Color(0xFFC1C8D6);

  // Area gambar acuan; semua koordinat di bawah memakai ruang ini.
  static const Rect _art = Rect.fromLTWH(40, 60, 1180, 720);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / _art.width, size.height / _art.height);
    canvas.save();
    canvas.translate(
      (size.width - _art.width * scale) / 2,
      (size.height - _art.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-_art.left, -_art.top);

    _paintKettlebell(canvas);
    _paintShaker(canvas);
    _paintDumbbell(canvas);
    _paintTreadmill(canvas);

    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  Path _poly(List<Offset> points) => Path()..addPolygon(points, true);

  RRect _rr(double l, double t, double r, double b, double radius) =>
      RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));

  void _paintTreadmill(Canvas canvas) {
    final mid = Color.lerp(navy, Colors.white, 0.13)!;
    final light = Color.lerp(navy, Colors.white, 0.27)!;
    final top = Color.lerp(navy, Colors.white, 0.45)!;

    // Pegangan tangan
    final rail = _line(navy, 18);
    canvas.drawLine(const Offset(208, 201), const Offset(300, 201), rail);
    canvas.drawLine(const Offset(690, 201), const Offset(764, 201), rail);

    // Dua tiang miring: bagian bawah terang, sambungan atas gelap
    void post(List<Offset> shape, Color upper) {
      final path = _poly(shape);
      canvas.drawPath(path, _fill(light));
      canvas.save();
      canvas.clipPath(path);
      canvas.drawRRect(_rr(250, 200, 720, 412, 26), _fill(upper));
      canvas.restore();
    }

    post(const [
      Offset(358, 260),
      Offset(420, 300),
      Offset(346, 670),
      Offset(292, 670),
    ], navy);
    post(const [
      Offset(633, 300),
      Offset(687, 300),
      Offset(628, 670),
      Offset(574, 670),
    ], mid);

    // Konsol: badan gelap, bidang atas terang, sisi kanan medium
    canvas.drawPath(
      _poly(const [
        Offset(228, 80),
        Offset(560, 80),
        Offset(750, 235),
        Offset(750, 318),
        Offset(415, 318),
        Offset(228, 165),
      ]),
      _fill(navy),
    );
    canvas.drawPath(
      Path()
        ..moveTo(558, 120)
        ..lineTo(750, 270)
        ..lineTo(750, 318)
        ..lineTo(545, 318)
        ..quadraticBezierTo(594, 285, 592, 232)
        ..quadraticBezierTo(590, 180, 558, 148)
        ..close(),
      _fill(mid),
    );
    canvas.drawPath(
      _poly(const [
        Offset(228, 80),
        Offset(560, 80),
        Offset(750, 235),
        Offset(750, 272),
        Offset(560, 122),
        Offset(228, 122),
      ]),
      _fill(top),
    );

    // Deck
    final deck = _rr(237, 653, 1108, 757, 52);
    canvas.drawRRect(deck, _fill(mid));
    canvas.save();
    canvas.clipRRect(deck);
    canvas.drawPath(
      Path()
        ..moveTo(237, 653)
        ..lineTo(595, 653)
        ..quadraticBezierTo(550, 665, 550, 705)
        ..quadraticBezierTo(550, 745, 595, 757)
        ..lineTo(237, 757)
        ..close(),
      _fill(navy),
    );
    canvas.restore();
    canvas.drawRRect(_rr(600, 678, 1082, 732, 27), _fill(light));

    // Aksen pink, menyala sesuai level
    Color lamp(int i) => Color.lerp(
      Color.lerp(navy, pink, 0.4)!,
      pink,
      (level - i).clamp(0.0, 1.0),
    )!;

    canvas.drawLine(
      const Offset(334, 120),
      const Offset(426, 120),
      _line(lamp(0), 24),
    );
    canvas.drawLine(
      const Offset(626, 176),
      const Offset(682, 221),
      _line(lamp(1), 26),
    );
    for (final x in [636.0, 1049.0]) {
      canvas.drawCircle(Offset(x, 705), 16, _fill(lamp(2)));
    }
  }

  void _paintKettlebell(Canvas canvas) {
    // Gagang
    canvas.drawPath(
      Path()
        ..moveTo(106, 400)
        ..lineTo(96, 325)
        ..quadraticBezierTo(94, 290, 128, 290)
        ..lineTo(190, 290)
        ..quadraticBezierTo(224, 290, 222, 325)
        ..lineTo(212, 400),
      _line(_grayMid, 30),
    );
    canvas.drawCircle(const Offset(170, 460), 90, _fill(_gray));
    canvas.drawCircle(const Offset(143, 462), 78, _fill(_grayDark));
    canvas.drawCircle(
      const Offset(146, 462),
      47,
      _fill(const Color(0xFFADB5C6)),
    );
    canvas.drawCircle(const Offset(154, 462), 38, _fill(_gray));
  }

  void _paintShaker(Canvas canvas) {
    // Gelas
    canvas.drawPath(
      _poly(const [
        Offset(866, 160),
        Offset(986, 160),
        Offset(968, 290),
        Offset(882, 290),
      ]),
      _fill(_gray),
    );
    canvas.drawPath(
      _poly(const [
        Offset(955, 160),
        Offset(986, 160),
        Offset(968, 290),
        Offset(945, 290),
      ]),
      _fill(_grayMid),
    );
    // Tutup
    canvas.drawPath(
      _poly(const [
        Offset(878, 154),
        Offset(894, 116),
        Offset(926, 88),
        Offset(956, 116),
        Offset(974, 154),
      ]),
      _fill(_gray),
    );
    canvas.drawRRect(_rr(852, 150, 998, 174, 12), _fill(_grayDark));
  }

  void _paintDumbbell(Canvas canvas) {
    canvas.drawRRect(_rr(995, 524, 1120, 552, 6), _fill(_grayMid));
    canvas.drawRRect(_rr(928, 510, 975, 566, 20), _fill(_grayMid));
    canvas.drawRRect(_rr(1160, 518, 1198, 558, 18), _fill(_grayDark));
    for (final x in [944.0, 1104.0]) {
      canvas.drawRRect(_rr(x, 490, x + 76, 586, 34), _fill(_grayDark));
      canvas.drawRRect(_rr(x + 22, 490, x + 76, 586, 27), _fill(_gray));
    }
  }

  @override
  bool shouldRepaint(covariant _TreadmillPainter oldDelegate) =>
      oldDelegate.level != level ||
      oldDelegate.navy != navy ||
      oldDelegate.pink != pink;
}
