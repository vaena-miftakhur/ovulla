import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

// Warna tema pink Ovulla
const Color _deepPink = Color(0xFFC8146E);
const Color _navy = Color(0xFF011837);

class AppColors {
  static const navy = Color(0xFF22283A);
  static const blue = Color(0xFF3F6390);
  static const sky = Color(0xFF7FB2E5);
  static const ice = Color(0xFFBADCFF);
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  void _open(String route) => Navigator.pushNamed(context, route);

  TextStyle _font(double size, FontWeight weight, Color color) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

  Widget _button(String label, Color color, String route) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () => _open(route),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: color.withValues(alpha: 0.5),
          shape: const StadiumBorder(),
        ),
        child: Text(label, style: _font(15.5, FontWeight.w800, Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomPaint(
          painter: const _SwirlBackgroundPainter(),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 16, 26, 10),
              child: Column(
                children: [
                  // 1. Bingkai nama aplikasi
                  const _NameBadge(),
                  // 2. Kalender dan test pack
                  const Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 300 / 250,
                        child: CustomPaint(painter: _CalendarTestPainter()),
                      ),
                    ),
                  ),
                  // 3. Judul dan penjelasan
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text.rich(
                      TextSpan(
                        text: 'Kenali ritme\n',
                        children: [
                          TextSpan(
                            text: 'tubuhmu',
                            style: GoogleFonts.playfairDisplay(
                              fontStyle: FontStyle.italic,
                              color: _deepPink,
                            ),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 38,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: _navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Prediksi menstruasi dan pendampingan promil, '
                    'semua ditemani Ovulla.',
                    textAlign: TextAlign.center,
                    style: _font(
                      13.5,
                      FontWeight.w600,
                      _navy,
                    ).copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  // 4. Satu tombol utama, lalu tautan teks untuk masuk
                  _button('Mulai sekarang', _navy, 'register'),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () => _open('login'),
                    child: Text.rich(
                      TextSpan(
                        text: 'Sudah punya akun? ',
                        style: _font(14, FontWeight.w600, _navy),
                        children: [
                          TextSpan(
                            text: 'Masuk',
                            style: _font(14, FontWeight.w800, Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bingkai ukiran kecil berisi nama aplikasi.
class _NameBadge extends StatelessWidget {
  const _NameBadge();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 101,
      child: CustomPaint(
        painter: const _BadgePainter(),
        child: Padding(
          // Nama berada di antara ukiran atas dan bawah
          padding: const EdgeInsets.fromLTRB(44, 34, 44, 22),
          child: FittedBox(
            child: Text(
              'Ovulla',
              style: GoogleFonts.playfairDisplay(
                fontSize: 30,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
                color: _deepPink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Latar pink terang dengan ulir di pojok kiri bawah dan kanan bawah.
class _SwirlBackgroundPainter extends CustomPainter {
  const _SwirlBackgroundPainter();

  // Ulir satu pojok, lalu dicerminkan ke kiri bawah dan diputar ke kanan bawah.
  // (x, y, jari-jari) relatif terhadap lebar layar, putaran awal, arah
  static const List<(double, double, double, double, double)> _swirls = [
    (0.07, 0.10, 0.17, 2.4, 1),
    (0.29, 0.03, 0.10, 0.6, -1),
    (0.01, 0.34, 0.08, 4.4, -1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // Gradasi: putih di atas, makin pink ke bawah
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFD6EB),
            Color(0xFFFF8CCB),
            Color(0xFFFF5FB4),
          ],
          stops: [0.0, 0.34, 0.68, 1.0],
        ).createShader(rect),
    );

    void corner() {
      for (final (x, y, r, start, dir) in _swirls) {
        _swirl(
          canvas,
          Offset(size.width * x, size.width * y),
          size.width * r,
          start,
          dir,
        );
      }
    }

    canvas.save(); // kiri bawah
    canvas.translate(0, size.height);
    canvas.scale(1, -1);
    corner();
    canvas.restore();

    canvas.save();
    canvas.translate(size.width, size.height);
    canvas.rotate(math.pi);
    corner(); // kanan bawah
    canvas.restore();
  }

  /// Ulir yang menebal lalu menggulung ke dalam.
  void _swirl(Canvas canvas, Offset c, double radius, double start, double dir) {
    const steps = 90;
    final maxWidth = radius * 0.2;
    final outer = <Offset>[];
    final inner = <Offset>[];

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = start + dir * t * math.pi * 3.3;
      final r = radius * (1.35 - 1.2 * math.pow(t, 0.72));
      final width = maxWidth * math.sin(math.pi * (0.02 + 0.8 * t));
      final unit = Offset(math.cos(angle), math.sin(angle));
      outer.add(c + unit * (r + width / 2));
      inner.add(c + unit * (r - width / 2));
    }

    final paint = Paint()..color = const Color(0xFFFF9ED6);
    canvas.drawPath(
      Path()..addPolygon([...outer, ...inner.reversed], true),
      paint,
    );
    // Ujung bulat di tengah ulir
    final end = (outer.last + inner.last) / 2;
    canvas.drawCircle(end, maxWidth * 0.42, paint);
  }

  @override
  bool shouldRepaint(_SwirlBackgroundPainter old) => false;
}

/// Bingkai berukir bernuansa vintage (kanvas 240 x 110).
class _BadgePainter extends CustomPainter {
  const _BadgePainter();

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 240, size.height / 110);
    canvas.drawPath(
      Path()
        ..moveTo(120, 5)
        ..cubicTo(131, 5, 134, 15, 143, 18)
        ..cubicTo(154, 11, 170, 15, 173, 26)
        ..cubicTo(196, 22, 213, 30, 213, 43)
        ..cubicTo(227, 43, 235, 51, 235, 60)
        ..cubicTo(235, 70, 227, 78, 213, 78)
        ..cubicTo(213, 92, 196, 99, 176, 95)
        ..cubicTo(168, 105, 150, 105, 140, 99)
        ..cubicTo(132, 103, 108, 103, 100, 99)
        ..cubicTo(90, 105, 72, 105, 64, 95)
        ..cubicTo(44, 99, 27, 92, 27, 78)
        ..cubicTo(13, 78, 5, 70, 5, 60)
        ..cubicTo(5, 51, 13, 43, 27, 43)
        ..cubicTo(27, 30, 44, 22, 67, 26)
        ..cubicTo(70, 15, 86, 11, 97, 18)
        ..cubicTo(106, 15, 109, 5, 120, 5)
        ..close(),
      _line(const Color(0xFFFFF3E4), 9),
    );
    canvas.drawPath(
      Path()
        ..moveTo(120, 5)
        ..cubicTo(131, 5, 134, 15, 143, 18)
        ..cubicTo(154, 11, 170, 15, 173, 26)
        ..cubicTo(196, 22, 213, 30, 213, 43)
        ..cubicTo(227, 43, 235, 51, 235, 60)
        ..cubicTo(235, 70, 227, 78, 213, 78)
        ..cubicTo(213, 92, 196, 99, 176, 95)
        ..cubicTo(168, 105, 150, 105, 140, 99)
        ..cubicTo(132, 103, 108, 103, 100, 99)
        ..cubicTo(90, 105, 72, 105, 64, 95)
        ..cubicTo(44, 99, 27, 92, 27, 78)
        ..cubicTo(13, 78, 5, 70, 5, 60)
        ..cubicTo(5, 51, 13, 43, 27, 43)
        ..cubicTo(27, 30, 44, 22, 67, 26)
        ..cubicTo(70, 15, 86, 11, 97, 18)
        ..cubicTo(106, 15, 109, 5, 120, 5)
        ..close(),
      _fill(const Color(0xFFF9C9DA)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(120, 5)
        ..cubicTo(131, 5, 134, 15, 143, 18)
        ..cubicTo(154, 11, 170, 15, 173, 26)
        ..cubicTo(196, 22, 213, 30, 213, 43)
        ..cubicTo(227, 43, 235, 51, 235, 60)
        ..cubicTo(235, 70, 227, 78, 213, 78)
        ..cubicTo(213, 92, 196, 99, 176, 95)
        ..cubicTo(168, 105, 150, 105, 140, 99)
        ..cubicTo(132, 103, 108, 103, 100, 99)
        ..cubicTo(90, 105, 72, 105, 64, 95)
        ..cubicTo(44, 99, 27, 92, 27, 78)
        ..cubicTo(13, 78, 5, 70, 5, 60)
        ..cubicTo(5, 51, 13, 43, 27, 43)
        ..cubicTo(27, 30, 44, 22, 67, 26)
        ..cubicTo(70, 15, 86, 11, 97, 18)
        ..cubicTo(106, 15, 109, 5, 120, 5)
        ..close(),
      _line(const Color(0xFFE58FAE), 2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(118, 22)
        ..cubicTo(108, 10, 92, 18, 99, 27)
        ..cubicTo(104, 33, 112, 27, 107, 23),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(122, 22)
        ..cubicTo(132, 10, 148, 18, 141, 27)
        ..cubicTo(136, 33, 128, 27, 133, 23),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(118, 27)
        ..cubicTo(100, 38, 78, 24, 60, 34)
        ..cubicTo(50, 40, 55, 50, 63, 45),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(122, 27)
        ..cubicTo(140, 38, 162, 24, 180, 34)
        ..cubicTo(190, 40, 185, 50, 177, 45),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(27, 51)
        ..cubicTo(14, 52, 13, 68, 27, 70)
        ..cubicTo(35, 71, 37, 61, 30, 60),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(213, 51)
        ..cubicTo(226, 52, 227, 68, 213, 70)
        ..cubicTo(205, 71, 203, 61, 210, 60),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(44, 82)
        ..cubicTo(60, 94, 82, 88, 100, 90)
        ..cubicTo(110, 91, 116, 82, 108, 81)
        ..cubicTo(102, 81, 104, 90, 120, 90),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(196, 82)
        ..cubicTo(180, 94, 158, 88, 140, 90)
        ..cubicTo(130, 91, 124, 82, 132, 81)
        ..cubicTo(138, 81, 136, 90, 120, 90),
      _line(const Color(0xFFC8146E), 1.6),
    );
    canvas.drawPath(
      Path()
        ..moveTo(120, 9)
        ..cubicTo(126, 16, 126, 20, 120, 27)
        ..cubicTo(114, 20, 114, 16, 120, 9)
        ..close(),
      _fill(const Color(0xFFC8146E)),
    );
    canvas.drawOval(
      Rect.fromLTWH(117.8, 29.8, 4.4, 4.4),
      _fill(const Color(0xFFC8146E)),
    );
  }

  @override
  bool shouldRepaint(_BadgePainter old) => false;
}

/// Kalender dan test pack dengan alas pendar putih (kanvas 300 x 250).
class _CalendarTestPainter extends CustomPainter {
  const _CalendarTestPainter();

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300, size.height / 250);

    // Alas: pendar putih lembut, datar tanpa bintang
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 214), width: 300, height: 66),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 218), width: 220, height: 32),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.save();
    canvas.translate(130, 120);
    canvas.rotate(-0.0873);
    canvas.translate(-130, -120);
    canvas.drawRRect(
      RRect.fromLTRBR(58, 48, 206, 198, const Radius.circular(18)),
      _fill(const Color(0xFFFFFFFF)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(58, 48, 206, 198, const Radius.circular(18)),
      _line(const Color(0xFF011837), 4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(58, 88)
        ..lineTo(58, 66)
        ..cubicTo(58, 56, 66, 48, 76, 48)
        ..lineTo(188, 48)
        ..cubicTo(198, 48, 206, 56, 206, 66)
        ..lineTo(206, 88)
        ..close(),
      _fill(const Color(0xFF011837)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(58, 88)
        ..lineTo(58, 66)
        ..cubicTo(58, 56, 66, 48, 76, 48)
        ..lineTo(188, 48)
        ..cubicTo(198, 48, 206, 56, 206, 66)
        ..lineTo(206, 88)
        ..close(),
      _line(const Color(0xFF011837), 4),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(76, 60, 138, 67, const Radius.circular(3.5)),
      _fill(const Color(0xFFFFFFFF).withValues(alpha: 0.35)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(87, 34, 97, 64, const Radius.circular(5)),
      _fill(const Color(0xFFFFC94A)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(87, 34, 97, 64, const Radius.circular(5)),
      _line(const Color(0xFF011837), 2.5),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(167, 34, 177, 64, const Radius.circular(5)),
      _fill(const Color(0xFFFFC94A)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(167, 34, 177, 64, const Radius.circular(5)),
      _line(const Color(0xFF011837), 2.5),
    );
    canvas.drawOval(
      Rect.fromLTWH(76, 104, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(102, 104, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(128, 104, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(154, 104, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(180, 104, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(76, 127, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(102, 127, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(128, 127, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(154, 127, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(180, 127, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(76, 150, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(96, 144, 20, 20),
      _fill(const Color(0xFF7FD8C4)),
    );
    canvas.drawOval(
      Rect.fromLTWH(122, 144, 20, 20),
      _fill(const Color(0xFF7FD8C4)),
    );
    canvas.drawOval(
      Rect.fromLTWH(148, 144, 20, 20),
      _fill(const Color(0xFFFD36AB)),
    );
    canvas.drawOval(
      Rect.fromLTWH(154.5, 150.5, 7, 7),
      _fill(const Color(0xFFFFFFFF)),
    );
    canvas.drawOval(
      Rect.fromLTWH(180, 150, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(76, 173, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(102, 173, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(128, 173, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(154, 173, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.drawOval(
      Rect.fromLTWH(180, 173, 8, 8),
      _fill(const Color(0xFFC5CCDC)),
    );
    canvas.restore();
    canvas.save();
    canvas.translate(222, 140);
    canvas.rotate(0.3491);
    canvas.translate(-222, -140);
    canvas.drawRRect(
      RRect.fromLTRBR(202, 62, 244, 212, const Radius.circular(21)),
      _fill(const Color(0xFFFFFFFF)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(202, 62, 244, 212, const Radius.circular(21)),
      _line(const Color(0xFF011837), 4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(202, 171)
        ..lineTo(244, 171)
        ..lineTo(244, 191)
        ..cubicTo(244, 219, 202, 219, 202, 191)
        ..close(),
      _fill(const Color(0xFF011837)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(202, 171)
        ..lineTo(244, 171)
        ..lineTo(244, 191)
        ..cubicTo(244, 219, 202, 219, 202, 191)
        ..close(),
      _line(const Color(0xFF011837), 4),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(210, 88, 236, 158, const Radius.circular(13)),
      _fill(const Color(0xFFFFF6E3)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(210, 88, 236, 158, const Radius.circular(13)),
      _line(const Color(0xFF011837), 3),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(215, 106, 231, 110.5, const Radius.circular(2)),
      _fill(const Color(0xFFE5486B)),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(215, 119, 231, 123.5, const Radius.circular(2)),
      _fill(const Color(0xFFE5486B)),
    );
    canvas.drawOval(
      Rect.fromLTWH(215, 179, 16, 16),
      _fill(const Color(0xFF7FD8C4)),
    );
    canvas.drawOval(
      Rect.fromLTWH(215, 179, 16, 16),
      _line(const Color(0xFFFFFFFF), 2.5),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(210, 70, 216, 86, const Radius.circular(3)),
      _fill(const Color(0xFFC5CCDC).withValues(alpha: 0.7)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CalendarTestPainter old) => false;
}

class SkyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.blue, Color(0xFF334A6E), AppColors.navy],
          stops: [0, 0.5, 1],
        ).createShader(rect),
    );

    // Sorot lampu dari atas.
    final beam = Path()
      ..moveTo(size.width * 0.38, -20)
      ..lineTo(size.width * 0.62, -20)
      ..lineTo(size.width * 0.9, size.height * 0.5)
      ..lineTo(size.width * 0.1, size.height * 0.5)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            AppColors.ice.withValues(alpha: 0.35),
            AppColors.ice.withValues(alpha: 0),
          ],
        ).createShader(rect)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    // Bintang.
    final random = math.Random(7);
    final star = Paint()..color = Colors.white.withValues(alpha: 0.35);
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height * 0.7,
        ),
        random.nextDouble() * 1.2 + 0.3,
        star,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Awan lembut berlapis, digambar langsung tanpa aset.
class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void cloud(Rect r, double opacity) {
      final w = r.width;
      final h = r.height;
      Rect puff(double x, double y, double radius) => Rect.fromCircle(
        center: Offset(r.left + w * x, r.top + h * y),
        radius: h * radius,
      );

      final path = Path()
        ..addOval(puff(0.22, 0.62, 0.30))
        ..addOval(puff(0.43, 0.42, 0.42))
        ..addOval(puff(0.66, 0.50, 0.36))
        ..addOval(puff(0.82, 0.67, 0.26))
        ..addRRect(
          RRect.fromLTRBR(
            r.left,
            r.top + h * 0.55,
            r.right,
            r.bottom,
            Radius.circular(h * 0.23),
          ),
        );

      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white.withValues(alpha: opacity),
              AppColors.sky.withValues(alpha: opacity * 0.55),
            ],
          ).createShader(r)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }

    // Belakang (lebih transparan) lalu depan.
    cloud(const Rect.fromLTWH(-30, 505, 170, 105), 0.45);
    cloud(const Rect.fromLTWH(260, 520, 170, 100), 0.45);
    cloud(const Rect.fromLTWH(65, 535, 260, 130), 0.95);
    cloud(const Rect.fromLTWH(-45, 590, 180, 90), 0.75);
    cloud(const Rect.fromLTWH(255, 595, 180, 90), 0.75);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}