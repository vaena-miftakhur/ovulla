import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_question.dart';

class SpermaStepPalette {
  static const Color pageBg = Color(0xFF3E84DC);
  static const Color skyDeep = Color(0xFF2F72C9);
  static const Color skyMid = Color(0xFF7CB4F0);
  static const Color skySoft = Color(0xFFDCEEFF);
  static const Color navySurface = Color(0xFF0B274D);
  static const Color cardBg = Colors.white;
  static const Color softBlueTint = Color(0xFF1D3A61);
  static const Color borderSoft = Color(0xFFD7E4F4);
  static const Color navyInk = Color(0xFF011837);
  static const Color slateBody = Color(0xFF1B3556);
  static const Color pinkAccent = Color(0xFFFD36AB);
  static const Color pinkSoft = Color(0xFFFFEFF6);
  static const Color pinkBorder = Color(0xFFF6B8D4);

  /// Gradasi ala PCOS (pekat -> soft -> pekat), pakai warna biru foto 1.
  static const LinearGradient skyWaveBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      skyDeep,
      skyMid,
      skySoft,
      skyMid,
      skyDeep,
    ],
    stops: [0.0, 0.24, 0.52, 0.78, 1.0],
  );
}

typedef SpermaStepValueChanged = void Function(double value);

/// Config ringan untuk dikirim ke tiap step widget (bukan abstract widget).
class SpermaStepConfig {
  final SpermaQuestion question;
  final double? value;
  final SpermaStepValueChanged onChanged;
  final VoidCallback onSubmitted;

  const SpermaStepConfig({
    required this.question,
    required this.value,
    required this.onChanged,
    required this.onSubmitted,
  });
}