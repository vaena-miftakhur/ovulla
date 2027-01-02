import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
class StripTestAnalyzer {
  /// Menganalisis citra strip tes (LH atau hCG) berdasarkan perbandingan
  /// intensitas/kegelapan pita warna pada area garis Tes (T) vs garis Kontrol (C).
  static Future<TestResultStatus> analyzeHcgStrip(String imagePath) async {
    try {
      final Uint8List bytes = await File(imagePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null || decoded.width < 10 || decoded.height < 10) {
        return TestResultStatus.negatif;
      }

      final resized = img.copyResize(
        decoded,
        width: 160,
        height: (160 * decoded.height / decoded.width).round().clamp(40, 320),
      );

      // Area tengah strip (menghindari pinggir frame)
      final int xStart = (resized.width * 0.25).round();
      final int xEnd = (resized.width * 0.75).round();

      // Band atas (area garis C) dan band bawah/tengah (area garis T)
      final double cBandDarkness = _measureBandDarkness(
        resized,
        xStart: xStart,
        xEnd: xEnd,
        yStart: (resized.height * 0.22).round(),
        yEnd: (resized.height * 0.42).round(),
      );

      final double tBandDarkness = _measureBandDarkness(
        resized,
        xStart: xStart,
        xEnd: xEnd,
        yStart: (resized.height * 0.52).round(),
        yEnd: (resized.height * 0.72).round(),
      );

      // Jika garis T memiliki intensitas warna/kegelapan yang sebanding atau jelas
      // dibanding area kontrol, anggap garis kedua terdeteksi (Positif).
      if (cBandDarkness > 0.02 && tBandDarkness >= cBandDarkness * 0.65) {
        return TestResultStatus.positif;
      }
      return TestResultStatus.negatif;
    } catch (_) {
      return TestResultStatus.negatif;
    }
  }

  static double _measureBandDarkness(
    img.Image image, {
    required int xStart,
    required int xEnd,
    required int yStart,
    required int yEnd,
  }) {
    final int safeX0 = xStart.clamp(0, image.width - 1);
    final int safeX1 = xEnd.clamp(safeX0 + 1, image.width);
    final int safeY0 = yStart.clamp(0, image.height - 1);
    final int safeY1 = yEnd.clamp(safeY0 + 1, image.height);

    double sumDarkness = 0;
    int count = 0;

    for (int y = safeY0; y < safeY1; y++) {
      for (int x = safeX0; x < safeX1; x++) {
        final pixel = image.getPixel(x, y);
        // Luminance ternormalisasi 0..1 (1 = sangat terang/putih)
        final lum = pixel.luminance / 255.0;
        final darkness = (1.0 - lum).clamp(0.0, 1.0);
        sumDarkness += darkness;
        count++;
      }
    }

    if (count == 0) return 0;
    return sumDarkness / count;
  }
}