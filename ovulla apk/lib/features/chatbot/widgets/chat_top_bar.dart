import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatTopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  const ChatTopBar({
    super.key,
    this.title = 'Ovulla Chat',
    this.onBack,
  });

  static const Color _ink = Color(0xFF2B2B33);

  @override
  Widget build(BuildContext context) {
    // Gradasi ikut naik sampai area status bar
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(16, topInset + 14, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFFFB5E8), Color(0xFFFF73DD)],
          stops: [0.0, 0.5, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onBack ?? () => Navigator.of(context).pop(),
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.chevron_left_rounded, color: _ink, size: 30),
              ),
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}