class BmiResult {
  final double heightCm;
  final double weightKg;
  final double bmi;

  const BmiResult({
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
  });

  double get heightM => heightCm / 100.0;
}

class BmiCalculator {
  static const double minHeightCm = 100;
  static const double maxHeightCm = 250;
  static const double minWeightKg = 30;
  static const double maxWeightKg = 250;

  static double? parseNumber(String raw) {
    final cleaned = raw.trim().replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }

  static String? validateHeightCm(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final h = parseNumber(trimmed);
    if (h == null) return 'Format angka tidak valid';
    if (h < minHeightCm || h > maxHeightCm) {
      return 'Masukkan tinggi ${minHeightCm.toInt()}–${maxHeightCm.toInt()} cm';
    }
    return null;
  }

  static String? validateWeightKg(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final w = parseNumber(trimmed);
    if (w == null) return 'Format angka tidak valid';
    if (w < minWeightKg || w > maxWeightKg) {
      return 'Masukkan berat ${minWeightKg.toInt()}–${maxWeightKg.toInt()} kg';
    }
    return null;
  }

  static BmiResult? calculateFromText({
    required String heightCmText,
    required String weightKgText,
  }) {
    if (validateHeightCm(heightCmText) != null ||
        validateWeightKg(weightKgText) != null) {
      return null;
    }

    final h = parseNumber(heightCmText);
    final w = parseNumber(weightKgText);
    if (h == null || w == null) return null;

    final heightM = h / 100.0;
    final rawBmi = w / (heightM * heightM);
    final roundedBmi = double.parse(rawBmi.toStringAsFixed(1));

    return BmiResult(
      heightCm: h,
      weightKg: w,
      bmi: roundedBmi,
    );
  }
}