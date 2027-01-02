import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_palette.dart';

/// Panduan tes hCG berbentuk buku kecil. Ketuk untuk memunculkan pop up.
class PromilHcgGuideCard extends StatelessWidget {
  /// [expanded] dan [onToggle] tidak dipakai lagi, dipertahankan supaya
  /// pemanggil lama tidak error.
  final bool expanded;
  final VoidCallback onToggle;
  final List<HcgGuideStepItem> steps;

  const PromilHcgGuideCard({
    super.key,
    required this.expanded,
    required this.onToggle,
    required this.steps,
  });

  void _openBook(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _HcgGuidePopup(steps: steps),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Buka buku Panduan Tes hCG',
      child: GestureDetector(
        onTap: () => _openBook(context),
        child: const _BookCover(),
      ),
    );
  }
}

/// Sampul buku catatan mini: pink, punggung buku, titik kuning, dan stiker
class _BookCover extends StatelessWidget {
  const _BookCover();

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.horizontal(
      left: Radius.circular(3),
      right: Radius.circular(8),
    );

    return Container(
      width: 60,
      height: 76,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD6247F).withValues(alpha: 0.3),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: CustomPaint(
        painter: const _NotebookPainter(spine: 8, dotRadius: 1.2, edge: 5),
        child: const Padding(
          padding: EdgeInsets.fromLTRB(11, 9, 3, 9),
          // Ikut mengecil kalau ukuran font HP diperbesar
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StickerText('Panduan', size: 13),
                _StickerText('hCG', size: 13, color: Color(0xFFE0247F)),
                SizedBox(height: 3),
                CustomPaint(size: Size(34, 14), painter: _MiniStickerPainter()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tulisan gemuk bergaris tepi kuning, seperti stiker
class _StickerText extends StatelessWidget {
  final String text;
  final double size;
  final Color color;

  const _StickerText(
    this.text, {
    required this.size,
    this.color = const Color(0xFFFF3D9A),
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          style: GoogleFonts.chewy(
            fontSize: size,
            height: 1.1,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * 0.3
              ..strokeJoin = StrokeJoin.round
              ..color = const Color(0xFFFFF98C),
          ),
        ),
        Text(
          text,
          style: GoogleFonts.chewy(fontSize: size, height: 1.1, color: color),
        ),
      ],
    );
  }
}

Path _sparklePath(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r)
  ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
  ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
  ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
  ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
  ..close();

void _drawFlower(Canvas canvas, Offset c, double r, Color petal, Color core) {
  for (var k = 0; k < 5; k++) {
    final p = c + Offset.fromDirection(k * 3.14159 * 2 / 5 - 1.5708, r * 0.6);
    canvas.drawCircle(p, r * 0.45, Paint()..color = petal);
  }
  canvas.drawCircle(c, r * 0.35, Paint()..color = core);
}

void _drawStar(Canvas canvas, Offset c, double r) {
  final path = Path();
  for (var k = 0; k < 10; k++) {
    final p =
        c +
        Offset.fromDirection(k * 3.14159 / 5 - 1.5708, k.isEven ? r : r * 0.48);
    k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  path.close();
  canvas.drawPath(path, Paint()..color = const Color(0xFF3FB8C4));
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.16
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFD9F8FA),
  );
}

/// Latar buku: pink, motif samar, punggung buku, dan deretan titik kuning
class _NotebookPainter extends CustomPainter {
  final double spine;
  final double dotRadius;
  final double edge;

  const _NotebookPainter({
    required this.spine,
    required this.dotRadius,
    required this.edge,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFF96CF),
    );

    // Bunga dan kilau samar
    const motif = Color(0x66FF6FB8);
    final unit = spine * 5;
    var row = 0;
    for (var y = unit * 0.5; y < size.height + unit; y += unit, row++) {
      var col = 0;
      for (
        var x = spine + (row.isOdd ? unit * 0.9 : unit * 0.25);
        x < size.width + unit;
        x += unit * 1.35, col++
      ) {
        final c = Offset(x, y);
        if ((row + col).isEven) {
          _drawFlower(canvas, c, unit * 0.3, motif, motif);
        } else {
          canvas.drawPath(
            _sparklePath(c, unit * 0.32),
            Paint()..color = motif,
          );
        }
      }
    }

    canvas.drawRect(
      Rect.fromLTWH(0, 0, spine, size.height),
      Paint()..color = const Color(0xFFFF6CB5),
    );

    final dot = Paint()..color = const Color(0xFFFFF06A);
    final gap = dotRadius * 4.2;
    for (var x = spine + gap * 0.7; x < size.width; x += gap) {
      canvas.drawCircle(Offset(x, edge), dotRadius, dot);
      canvas.drawCircle(Offset(x, size.height - edge), dotRadius, dot);
    }
  }

  @override
  bool shouldRepaint(_NotebookPainter old) =>
      old.spine != spine || old.dotRadius != dotRadius || old.edge != edge;
}

/// Bintang, bunga, dan hati kecil di sampul
class _MiniStickerPainter extends CustomPainter {
  const _MiniStickerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _drawStar(canvas, const Offset(7, 7), 6.5);
    _drawFlower(
      canvas,
      const Offset(27, 7),
      6.5,
      const Color(0xFFFFE94F),
      const Color(0xFFFF9F1C),
    );
    canvas.drawPath(
      _sparklePath(const Offset(17, 8), 4),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_MiniStickerPainter old) => false;
}

/// Pop up bergradasi pink bermotif berisi daftar langkah
class _HcgGuidePopup extends StatelessWidget {
  final List<HcgGuideStepItem> steps;

  const _HcgGuidePopup({required this.steps});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 32),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF9FD0), Color(0xFFFFD3EA), Color(0xFFFFF0F8)],
            ),
          ),
          child: CustomPaint(
            painter: const _PopupMotifPainter(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 6, 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Panduan Tes hCG',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: PromilHcgPalette.cardNavy,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: PromilHcgPalette.cardNavy,
                        ),
                      ),
                    ],
                  ),
                ),
                // Daftar bisa digulir kalau layarnya pendek
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Column(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          _GuideStep(number: i + 1, item: steps[i]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Motif ulir dan kepingan salju
class _PopupMotifPainter extends CustomPainter {
  const _PopupMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    var row = 0;
    for (var y = 40.0; y < size.height + 50; y += 130, row++) {
      final left = row.isOdd;
      final c = Offset(left ? 24 : size.width - 30, y);
      final path = Path()..moveTo(c.dx, c.dy);
      for (var t = 0.02; t <= 1.0; t += 0.02) {
        final angle = t * 3.5 * 3.14159 * (left ? -1 : 1);
        final offset = Offset.fromDirection(angle, 48 * t);
        path.lineTo(c.dx + offset.dx, c.dy + offset.dy);
      }
      canvas.drawPath(path, swirl);
    }

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;

    var i = 0;
    for (var y = 22.0; y < size.height; y += 66, i++) {
      final c = Offset(size.width * ((i * 0.37 + 0.6) % 1.0), y);
      for (var k = 0; k < 3; k++) {
        final d = Offset.fromDirection(k * 3.14159 / 3, i.isEven ? 7 : 4.5);
        canvas.drawLine(c - d, c + d, snow);
      }
    }
  }

  @override
  bool shouldRepaint(_PopupMotifPainter oldDelegate) => false;
}

/// Satu langkah: nomor, ilustrasi, lalu teks
class _GuideStep extends StatelessWidget {
  final int number;
  final HcgGuideStepItem item;

  const _GuideStep({required this.number, required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$number.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: PromilHcgPalette.peakPink,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFFB8DA),
            ),
            child: CustomPaint(
              size: const Size(36, 36),
              painter: _HcgArtPainter(_HcgArt.fromText(item.text)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              item.text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PromilHcgPalette.cardNavy,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Jenis ilustrasi, dipilih dari isi teks langkah.
enum _HcgArt {
  calendar,
  morningUrine,
  dip,
  timer,
  faintLine;

  static _HcgArt fromText(String text) {
    final t = text.toLowerCase();
    if (t.contains('samar')) return faintLine;
    if (t.contains('celup')) return dip;
    if (t.contains('urine')) return morningUrine;
    if (t.contains('baca')) return timer;
    return calendar;
  }
}

/// Ikon dua warna, digambar pada kanvas acuan 40 x 40.
class _HcgArtPainter extends CustomPainter {
  final _HcgArt art;

  const _HcgArtPainter(this.art);

  static const Color _pink = PromilHcgPalette.peakPink;
  static const Color _navy = PromilHcgPalette.cardNavy;
  static const Color _soft = Color(0xFFFF9CCB);
  static const Color _urine = Color(0xFFFFD66B);
  static const Color _sun = Color(0xFFFFB534);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  RRect _rr(double l, double t, double w, double h, double r) =>
      RRect.fromLTRBR(l, t, l + w, t + h, Radius.circular(r));

  /// Wadah urine dengan isi kuning.
  void _cup(Canvas canvas, double l, double t, double w, double h) {
    final cup = Path()
      ..moveTo(l, t)
      ..lineTo(l + w, t)
      ..lineTo(l + w - 2, t + h)
      ..lineTo(l + 2, t + h)
      ..close();
    canvas.drawPath(cup, _fill(Colors.white));
    canvas.drawPath(
      Path()
        ..moveTo(l + 1, t + h * 0.45)
        ..lineTo(l + w - 1, t + h * 0.45)
        ..lineTo(l + w - 2, t + h)
        ..lineTo(l + 2, t + h)
        ..close(),
      _fill(_urine),
    );
    canvas.drawPath(cup, _line(_navy, 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40, size.height / 40);
    switch (art) {
      case _HcgArt.calendar:
        canvas.drawRRect(_rr(5, 7, 30, 29, 6), _fill(Colors.white));
        canvas.drawRRect(
          RRect.fromLTRBAndCorners(
            5,
            7,
            35,
            16,
            topLeft: const Radius.circular(6),
            topRight: const Radius.circular(6),
          ),
          _fill(_pink),
        );
        for (final x in [13.0, 27.0]) {
          canvas.drawLine(Offset(x, 4), Offset(x, 10), _line(_navy, 3));
        }
        canvas.drawPath(
          Path()
            ..moveTo(13, 26)
            ..lineTo(18, 31)
            ..lineTo(27, 22),
          _line(_pink, 3.5),
        );

      case _HcgArt.morningUrine:
        // Matahari terbit di belakang wadah
        canvas.drawCircle(const Offset(13, 15), 7, _fill(_sun));
        for (final ray in const [
          [Offset(13, 2), Offset(13, 5)],
          [Offset(3, 6), Offset(5.5, 8.5)],
          [Offset(23, 6), Offset(20.5, 8.5)],
          [Offset(1, 15), Offset(3.5, 15)],
        ]) {
          canvas.drawLine(ray[0], ray[1], _line(_sun, 2.2));
        }
        _cup(canvas, 16, 18, 20, 19);
        canvas.drawRRect(_rr(14, 15, 24, 5, 2), _fill(_pink));

      case _HcgArt.dip:
        _cup(canvas, 6, 19, 28, 19);
        // Test pack tercelup, ujung bawah di dalam cairan
        canvas.drawRRect(_rr(15, 2, 10, 31, 3), _fill(Colors.white));
        canvas.drawRRect(_rr(15, 2, 10, 10, 3), _fill(_pink));
        canvas.drawRRect(_rr(15, 2, 10, 31, 3), _line(_navy, 1.8));
        // Garis batas MAX
        canvas.drawLine(
          const Offset(15, 24),
          const Offset(25, 24),
          _line(_pink, 2.4),
        );
        canvas.drawLine(
          const Offset(28, 24),
          const Offset(31, 24),
          _line(_navy, 1.6),
        );

      case _HcgArt.timer:
        canvas.drawLine(
          const Offset(20, 4),
          const Offset(20, 9),
          _line(_navy, 3.5),
        );
        canvas.drawLine(
          const Offset(15, 4),
          const Offset(25, 4),
          _line(_navy, 3.5),
        );
        canvas.drawLine(
          const Offset(31, 10),
          const Offset(33.5, 12.5),
          _line(_navy, 3),
        );
        canvas.drawCircle(const Offset(20, 23), 15, _fill(Colors.white));
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(20, 23), radius: 11),
          -1.5708,
          2.0944,
          true,
          _fill(_pink),
        );
        canvas.drawCircle(const Offset(20, 23), 15, _line(_navy, 2.4));
        canvas.drawCircle(const Offset(20, 23), 2.2, _fill(_navy));

      case _HcgArt.faintLine:
        // Strip: satu garis jelas, satu garis samar
        canvas.drawRRect(_rr(2, 6, 30, 16, 5), _fill(Colors.white));
        canvas.drawRRect(_rr(2, 6, 30, 16, 5), _line(_navy, 1.8));
        canvas.drawLine(
          const Offset(13, 10),
          const Offset(13, 18),
          _line(_pink, 3.2),
        );
        canvas.drawLine(
          const Offset(22, 10),
          const Offset(22, 18),
          _line(_soft.withValues(alpha: 0.5), 3.2),
        );
        // Panah ulangi
        canvas.drawCircle(const Offset(28, 28), 10.5, _fill(_pink));
        canvas.drawArc(
          Rect.fromCircle(center: const Offset(28, 28), radius: 5.5),
          -0.6,
          4.8,
          false,
          _line(Colors.white, 2.2),
        );
        canvas.drawPath(
          Path()
            ..moveTo(29.5, 22)
            ..lineTo(33.5, 25)
            ..lineTo(29, 27)
            ..close(),
          _fill(Colors.white),
        );
    }
  }

  @override
  bool shouldRepaint(_HcgArtPainter old) => old.art != art;
}