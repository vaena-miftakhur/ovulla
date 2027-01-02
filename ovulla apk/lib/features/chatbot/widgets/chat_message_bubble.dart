import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/chatbot/models/ovulla_chat_message.dart';
import 'package:ovulla/features/chatbot/widgets/ovulla_floating_mascot.dart';

class ChatMessageBubble extends StatelessWidget {
  final OvullaChatMessage message;
  final Widget? mascotWidget;

  const ChatMessageBubble({
    super.key,
    required this.message,
    this.mascotWidget,
  });

  static const Color _ink = Color(0xFF2B2B33);

  Widget _bubble({required bool tailLeft}) {
    return CustomPaint(
      painter: _BubblePainter(tailLeft: tailLeft),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Text(
          message.text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _ink,
            height: 1.35,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isOvulla = message.sender == ChatSender.ovulla;

    if (!isOvulla) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20, left: 56, right: 4),
        child: Align(
          alignment: Alignment.centerRight,
          child: _bubble(tailLeft: false),
        ),
      );
    }

    // Ovulla: avatar maskot bulat + bubble
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, right: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            clipBehavior: Clip.antiAlias,
            child: mascotWidget ?? const OvullaMascotAvatar(size: 42),
          ),
          const SizedBox(width: 10),
          Flexible(child: _bubble(tailLeft: true)),
        ],
      ),
    );
  }
}

/// Bubble membulat bergradasi pink dengan ekor kecil di bawah.
class _BubblePainter extends CustomPainter {
  final bool tailLeft;
  const _BubblePainter({required this.tailLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(22)));

    // Ekor digambar untuk sisi kiri, lalu dicerminkan untuk sisi kanan
    double x(double v) => tailLeft ? v : w - v;
    final tail = Path()
      ..moveTo(x(18), h - 4)
      ..lineTo(x(19), h + 10)
      ..quadraticBezierTo(x(27), h + 2, x(38), h - 1)
      ..lineTo(x(38), h - 4)
      ..close();
    final shape = Path.combine(PathOperation.union, body, tail);

    canvas.drawShadow(shape, const Color(0x662B2B33), 3, false);
    canvas.drawPath(
      shape,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFEAF8), Color(0xFFFFA9E2), Color(0xFFFF73D3)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h + 10)),
    );
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) =>
      oldDelegate.tailLeft != tailLeft;
}