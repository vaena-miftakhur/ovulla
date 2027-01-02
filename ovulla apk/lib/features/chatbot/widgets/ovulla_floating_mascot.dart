import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OvullaMascotAvatar extends StatelessWidget {
  final double size;
  final String assetPath;
  final BoxFit fit;

  const OvullaMascotAvatar({
    super.key,
    required this.size,
    this.assetPath = 'assets/image/ovulla_mascot.png',
    this.fit = BoxFit.contain,
  });

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: fit,
        errorBuilder: (_, __, ___) => _FallbackMascot(size: size),
      ),
    );
  }
}

class _FallbackMascot extends StatelessWidget {
  final double size;

  const _FallbackMascot({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFD6EC), OvullaMascotAvatar._pink],
        ),
      ),
      child: Center(
        child: Container(
          width: size * 0.72,
          height: size * 0.72,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: OvullaMascotAvatar._navy, width: 1.8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _eyeDot(size),
                  SizedBox(width: size * 0.14),
                  _eyeDot(size),
                ],
              ),
              SizedBox(height: size * 0.06),
              Container(
                width: size * 0.22,
                height: size * 0.09,
                decoration: BoxDecoration(
                  color: OvullaMascotAvatar._pink,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eyeDot(double size) => Container(
        width: size * 0.09,
        height: size * 0.09,
        decoration: const BoxDecoration(
          color: OvullaMascotAvatar._navy,
          shape: BoxShape.circle,
        ),
      );
}

/// Maskot besar melayang di pojok kanan bawah dengan cahaya pink yang memancar dari bawah.
class OvullaFloatingMascot extends StatefulWidget {
  final VoidCallback onTap;
  final Widget? mascotWidget;
  final String assetPath;
  final double mascotSize;
  final String bubbleText;

  const OvullaFloatingMascot({
    super.key,
    required this.onTap,
    this.mascotWidget,
    this.assetPath = 'assets/image/ovulla_mascot.png',
    this.mascotSize = 86,
    this.bubbleText = 'Chat aku, yuk!',
  });

  @override
  State<OvullaFloatingMascot> createState() => _OvullaFloatingMascotState();
}

class _OvullaFloatingMascotState extends State<OvullaFloatingMascot> {
  ScrollNotificationObserverState? _observer;
  bool _showBubble = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Scaffold menyiarkan notifikasi scroll, jadi home screen tidak perlu diubah
    _observer?.removeListener(_onScroll);
    _observer = ScrollNotificationObserver.maybeOf(context);
    _observer?.addListener(_onScroll);
  }

  @override
  void dispose() {
    _observer?.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll(ScrollNotification notification) {
    // Geser ke samping (carousel dan semacamnya) diabaikan
    if (notification.metrics.axis != Axis.vertical) return;
    final atTop = notification.metrics.pixels <= 8;
    if (atTop != _showBubble && mounted) {
      setState(() => _showBubble = atTop);
    }
  }

  Widget _bubble() {
    return IgnorePointer(
      ignoring: !_showBubble,
      child: AnimatedOpacity(
        opacity: _showBubble ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedScale(
          scale: _showBubble ? 1 : 0.7,
          alignment: Alignment.bottomRight,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: GestureDetector(
            onTap: widget.onTap,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFFFD36AB), width: 1.4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF011837).withValues(alpha: 0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.bubbleText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF011837),
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
                // Ekor balon, mengarah ke maskot
                const Padding(
                  padding: EdgeInsets.only(right: 28),
                  child: CustomPaint(
                    size: Size(12, 8),
                    painter: _TailPainter(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double baseDiameter = widget.mascotSize * 0.84;
    final double baseHeight = baseDiameter / 2;

    final Widget mascot = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: SizedBox(
        width: widget.mascotSize,
        height: widget.mascotSize + (baseHeight * 0.25),
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // Cahaya pink dari bawah, memancar ke atas di belakang maskot
            Positioned(
              bottom: 0,
              child: CustomPaint(
                size: Size(widget.mascotSize * 0.90, widget.mascotSize * 0.70),
                painter: const _PinkLightPainter(),
              ),
            ),
            Positioned(
              bottom: baseHeight * 0.12,
              child: widget.mascotWidget ??
                  OvullaMascotAvatar(
                    size: widget.mascotSize,
                    assetPath: widget.assetPath,
                    fit: BoxFit.contain,
                  ),
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [_bubble(), mascot],
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, -1.4)
      ..lineTo(size.width * 0.65, size.height)
      ..lineTo(size.width, -1.4);
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFD36AB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _TailPainter oldDelegate) => false;
}

class _PinkLightPainter extends CustomPainter {
  const _PinkLightPainter();

  static const Color _pink = Color(0xFFFD36AB);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final baseY = h - h * 0.13; // titik sumber cahaya

    // Sorot cahaya: sempit di bawah, melebar ke atas lalu memudar
    void beam(double bottomWidth, double topWidth, double alpha, double blur) {
      final path = Path()
        ..moveTo(w / 2 - w * bottomWidth / 2, baseY)
        ..lineTo(w / 2 - w * topWidth / 2, h * 0.08)
        ..lineTo(w / 2 + w * topWidth / 2, h * 0.08)
        ..lineTo(w / 2 + w * bottomWidth / 2, baseY)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              _pink.withValues(alpha: alpha),
              _pink.withValues(alpha: alpha * 0.4),
              _pink.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(Rect.fromLTRB(0, h * 0.08, w, baseY))
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    beam(0.70, 0.86, 0.28, w * 0.055);
    beam(0.52, 0.58, 0.26, w * 0.035);

    // Sumber cahaya: halo pink dengan inti putih terang
    void glow(double width, double height, Color color, double blur) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w / 2, baseY),
          width: w * width,
          height: h * height,
        ),
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
      );
    }

    glow(0.80, 0.20, _pink.withValues(alpha: 0.40), w * 0.05);
    glow(0.62, 0.13, const Color(0xCCFF8FD0), w * 0.03);
    glow(0.52, 0.09, Colors.white, w * 0.02);
  }

  @override
  bool shouldRepaint(covariant _PinkLightPainter oldDelegate) => false;
}