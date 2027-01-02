import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OvullaBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const OvullaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const Color _navy = Color(0xFF0D2454);
  static const Color _muted = Color(0xFF8A93A6);

  static const _items = ['Beranda', 'Kalender', 'Berbagi Cerita', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        // Hanya dua sudut atas yang melengkung.
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Color(0x1F0D2454),
            blurRadius: 18,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(child: _buildItem(i)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(int index) {
    final label = _items[index];
    final active = index == currentIndex;
    final color = active ? _navy : _muted;

    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (index == 3)
              Icon(
                active ? Icons.person_rounded : Icons.person_outline_rounded,
                size: 24,
                color: color,
              )
            else
              CustomPaint(
                size: const Size.square(24),
                painter: switch (index) {
                  0 => _HomePainter(color: color, filled: active),
                  1 => _CalendarPainter(color: color, filled: active),
                  _ => _ChatHeartPainter(color: color, filled: active),
                },
              ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Paint _iconPaint(Color color, bool filled) => Paint()
  ..color = color
  ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
  ..strokeWidth = 1.8
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// Rumah dengan sudut lembut dan pintu melengkung.
class _HomePainter extends CustomPainter {
  const _HomePainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);

    final house = Path()
      ..moveTo(3, 11)
      ..quadraticBezierTo(3, 9.6, 4.2, 8.7)
      ..lineTo(10.4, 3.6)
      ..quadraticBezierTo(12, 2.4, 13.6, 3.6)
      ..lineTo(19.8, 8.7)
      ..quadraticBezierTo(21, 9.6, 21, 11)
      ..lineTo(21, 18)
      ..quadraticBezierTo(21, 21.5, 17.5, 21.5)
      ..lineTo(6.5, 21.5)
      ..quadraticBezierTo(3, 21.5, 3, 18)
      ..close();
    final door = Path()
      ..moveTo(9, 18)
      ..lineTo(9, 15.5)
      ..cubicTo(9, 11.5, 15, 11.5, 15, 15.5)
      ..lineTo(15, 18);

    canvas.drawPath(house, _iconPaint(color, filled));
    canvas.drawPath(door, _iconPaint(filled ? Colors.white : color, false));
  }

  @override
  bool shouldRepaint(_HomePainter old) =>
      old.color != color || old.filled != filled;
}

/// Kalender dengan tetesan sebagai penanda siklus.
class _CalendarPainter extends CustomPainter {
  const _CalendarPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);

    final box = RRect.fromLTRBR(3, 4.5, 21, 21.5, const Radius.circular(5.5));
    canvas.drawRRect(box, _iconPaint(color, filled));

    // Dua gantungan di atas.
    final line = _iconPaint(color, false);
    canvas.drawLine(const Offset(8, 2.5), const Offset(8, 6), line);
    canvas.drawLine(const Offset(16, 2.5), const Offset(16, 6), line);

    final detail = filled ? Colors.white : color;
    canvas.drawLine(
      const Offset(4.5, 9.3),
      const Offset(19.5, 9.3),
      _iconPaint(detail, false)..strokeWidth = 1.4,
    );

    final drop = Path()
      ..moveTo(12, 11.5)
      ..cubicTo(13.2, 13.2, 14.8, 14.8, 14.8, 16.4)
      ..cubicTo(14.8, 20, 9.2, 20, 9.2, 16.4)
      ..cubicTo(9.2, 14.8, 10.8, 13.2, 12, 11.5)
      ..close();
    canvas.drawPath(drop, Paint()..color = detail);
  }

  @override
  bool shouldRepaint(_CalendarPainter old) =>
      old.color != color || old.filled != filled;
}

/// Bubble chat dengan hati kecil: garis saat diam, terisi saat aktif.
class _ChatHeartPainter extends CustomPainter {
  const _ChatHeartPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);

    final body = Path()..addOval(const Rect.fromLTRB(2.5, 2, 21.5, 20.5));
    final tail = Path()
      ..moveTo(4.5, 14.5)
      ..quadraticBezierTo(4.5, 19, 2.5, 22)
      ..quadraticBezierTo(7, 22, 10.5, 19.5)
      ..close();
    final bubble = Path.combine(PathOperation.union, body, tail);

    final heart = Path()
      ..moveTo(12, 15.4)
      ..cubicTo(6.4, 12, 7.6, 7.4, 10, 7.4)
      ..cubicTo(11.1, 7.4, 12, 8.2, 12, 9.1)
      ..cubicTo(12, 8.2, 12.9, 7.4, 14, 7.4)
      ..cubicTo(16.4, 7.4, 17.6, 12, 12, 15.4)
      ..close();

    canvas.drawPath(
      bubble,
      Paint()
        ..color = color
        ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(heart, Paint()..color = filled ? Colors.white : color);
  }

  @override
  bool shouldRepaint(_ChatHeartPainter old) =>
      old.color != color || old.filled != filled;
}
