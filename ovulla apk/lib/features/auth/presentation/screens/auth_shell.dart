import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/onboarding/presentation/screens/welcome_screen.dart'
    show AppColors;

TextStyle appFont(double size, FontWeight weight, [Color? color]) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.navy,
    );

/// Bagian atas pink-putih berisi bingkai Ovulla + card putih dari bawah.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.onClose,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;
    final header = keyboardOpen ? 44.0 : 156.0;
    final animation =
        ModalRoute.of(context)?.animation ?? kAlwaysCompleteAnimation;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: const Color(0xFFFF8CCB),
        // Seluruh halaman (bagian pink + card) digulir bersama
        body: LayoutBuilder(
          builder: (context, constraints) {
            final top = media.padding.top + header;

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomPaint(
                    painter: _AuthHeaderPainter(cardTop: top),
                    child: SizedBox(
                      height: top,
                      // Bingkai disembunyikan saat keyboard muncul
                      child: keyboardOpen
                          ? null
                          : Padding(
                              padding: EdgeInsets.only(top: media.padding.top),
                              child: const Align(
                                alignment: Alignment(0, -0.35),
                                child: _NameBadge(),
                              ),
                            ),
                    ),
                  ),
                  SlideTransition(
                    position: animation.drive(
                      Tween(
                        begin: const Offset(0, 1),
                        end: Offset.zero,
                      ).chain(CurveTween(curve: Curves.easeOutCubic)),
                    ),
                    child: ConstrainedBox(
                      // Card minimal setinggi sisa layar
                      constraints: BoxConstraints(
                        minHeight: math.max(0, constraints.maxHeight - top),
                      ),
                      child: Material(
                        color: Colors.white,
                        clipBehavior: Clip.antiAlias,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            26,
                            26,
                            26,
                            24 + media.padding.bottom,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  InkWell(
                                    onTap:
                                        onClose ??
                                        () => Navigator.maybePop(context),
                                    borderRadius: BorderRadius.circular(16),
                                    child: const SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: Center(
                                        child: Icon(
                                          Icons.close_rounded,
                                          color: AppColors.navy,
                                          size: 22,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: appFont(25, FontWeight.w800),
                                    ),
                                  ),
                                  const SizedBox(width: 38), // penyeimbang lebar icon (28) + jarak (10)
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                subtitle,
                                textAlign: TextAlign.center,
                                style: appFont(
                                  13,
                                  FontWeight.w500,
                                  AppColors.blue,
                                ).copyWith(height: 1.5),
                              ),
                              const SizedBox(height: 24),
                              ...children,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.isPassword = false,
    this.keyboardType,
    this.capitalization = TextCapitalization.none,
  });

  final String label, hint;
  final IconData icon;
  final TextEditingController controller;
  final bool isPassword;
  final TextInputType? keyboardType;
  final TextCapitalization capitalization;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;

  OutlineInputBorder _border(double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: AppColors.navy, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: appFont(13.5, FontWeight.w800)),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller,
            obscureText: widget.isPassword && _hidden,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.capitalization,
            style: appFont(14, FontWeight.w600),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: appFont(
                13.5,
                FontWeight.w500,
                const Color(0xFF7D8799),
              ),
              prefixIcon: Icon(widget.icon, color: AppColors.navy),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _hidden ? 'Tampilkan' : 'Sembunyikan',
                      color: AppColors.navy,
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              enabledBorder: _border(1.4),
              focusedBorder: _border(2.2),
            ),
          ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.navy,
          disabledBackgroundColor: AppColors.navy,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
        child: loading
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Text(label, style: appFont(15.5, FontWeight.w800, Colors.white)),
      ),
    );
  }
}

/// Garis "atau" + tombol Google.
class GoogleSection extends StatelessWidget {
  const GoogleSection({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: AppColors.ice));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            line,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('atau', style: appFont(13, FontWeight.w600)),
            ),
            line,
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.sky, width: 1.5),
              shape: const StadiumBorder(),
            ),
            icon: Image.asset(
              'assets/image/google.webp',
              width: 20,
              height: 20,
              errorBuilder: (_, _, _) =>
                  Icon(Icons.g_mobiledata_rounded, color: AppColors.navy),
            ),
            label: Text(label, style: appFont(14.5, FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}

class FooterLink extends StatelessWidget {
  const FooterLink({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question, action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      child: Text.rich(
        TextSpan(
          text: question,
          style: appFont(14, FontWeight.w600),
          children: [
            TextSpan(
              text: action,
              style: appFont(14, FontWeight.w800, AppColors.blue),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bingkai ukiran berisi nama aplikasi, sama seperti di welcome screen.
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
          padding: const EdgeInsets.fromLTRB(44, 34, 44, 22),
          child: FittedBox(
            child: Text(
              'Ovulla',
              style: GoogleFonts.playfairDisplay(
                fontSize: 30,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFC8146E),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gradasi putih ke pink dengan ulir di kedua pojok bawah bagian atas.
class _AuthHeaderPainter extends CustomPainter {
  /// Posisi tepi atas card putih.
  final double cardTop;

  const _AuthHeaderPainter({required this.cardTop});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFD6EB), Color(0xFFFF8CCB)],
          stops: [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.width, cardTop)),
    );

    void corner() {
      _swirl(canvas, const Offset(16, -22), 30, 2.4, 1);
      _swirl(canvas, const Offset(58, -2), 18, 0.6, -1);
      _swirl(canvas, const Offset(6, -70), 14, 4.4, -1);
    }

    canvas.save(); // pojok kiri
    canvas.translate(0, cardTop);
    corner();
    canvas.restore();

    canvas.save(); // pojok kanan, dicerminkan
    canvas.translate(size.width, cardTop);
    canvas.scale(-1, 1);
    corner();
    canvas.restore();
  }

  /// Ulir yang menebal lalu menggulung ke dalam.
  void _swirl(Canvas canvas, Offset c, double radius, double start, double dir) {
    const steps = 80;
    final maxWidth = radius * 0.24;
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

    final paint = Paint()..color = Colors.white.withValues(alpha: 0.75);
    canvas.drawPath(
      Path()..addPolygon([...outer, ...inner.reversed], true),
      paint,
    );
    canvas.drawCircle((outer.last + inner.last) / 2, maxWidth * 0.42, paint);
  }

  @override
  bool shouldRepaint(_AuthHeaderPainter old) => old.cardTop != cardTop;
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