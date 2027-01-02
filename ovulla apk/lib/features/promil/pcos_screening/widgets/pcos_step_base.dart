import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_question.dart';

class PcosStepPalette {
  static const Color pageBg = Color(0xFFF4F8FE);
  static const Color cardBg = Colors.white;
  static const Color softBlueTint = Color(0xFFEAF2FC);
  static const Color borderSoft = Color(0xFFD7E4F4);
  static const Color navyInk = Color(0xFF011837);
  static const Color slateBody = Color(0xFF4B6282);
  static const Color pinkAccent = Color(0xFFFD36AB);
  static const Color pinkMid = Color(0xFFFF8ED0);
  static const Color pinkSoft = Color(0xFFFFEFF6);
  static const Color pinkBorder = Color(0xFFF6B8D4);

  /// Gradasi pink -> pink soft -> pink (untuk bagian pertanyaan / step).
  static const LinearGradient pinkWaveBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      pinkAccent,
      pinkMid,
      Color(0xFFFFEBF6),
      pinkMid,
      pinkAccent,
    ],
    stops: [0.0, 0.24, 0.52, 0.78, 1.0],
  );
}

class PcosStepConfig {
  final PcosQuestion question;
  final int? selectedScore;
  final ValueChanged<int> onSelect;
  final VoidCallback? onSubmitted;

  const PcosStepConfig({
    required this.question,
    required this.selectedScore,
    required this.onSelect,
    this.onSubmitted,
  });
}