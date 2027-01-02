import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PromilHcgPalette {
  static const Color cardNavy = Color(0xFF011837);
  static const Color navy = Color(0xFF0B1E3B);
  static const Color slateBlue = Color(0xFF3E5879);
  static const Color mutedGrey = Color(0xFF6B7280);
  static const Color peakPink = Color(0xFFFD36AB);
  static const Color pinkSoft = Color(0xFFFFEFF6);
  static const Color cardBorder = Color(0xFFD6E2F0);
  static const Color surfaceSoft = Color(0xFFF6F9FD);
  static const Color positiveGreen = Color(0xFF157347);
  static const Color positiveBg = Color(0xFFE7F5EE);
  static const Color positiveBorder = Color(0xFF9ED5B8);

  static const List<String> months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agt',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static TextStyle font(
    double size,
    FontWeight weight, {
    Color color = navy,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  static String formatShortDate(DateTime d) => '${d.day}${months[d.month - 1]}';

  static String formatClock(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }
}

class HcgGuideStepItem {
  final IconData icon;
  final String text;

  const HcgGuideStepItem({required this.icon, required this.text});
}