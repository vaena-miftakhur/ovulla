enum PcosRiskLevel {
  rendah,
  sedang,
  tinggi,
}

class PcosScreeningResult {
  final PcosRiskLevel riskLevel;
  final int totalScore;
  final int maxScore;
  final String headline;
  final String summary;
  final List<String> nextSteps;
  final String disclaimer;
  final double? confidencePercent;
  final String? modelFile;
  final Map<String, num> inputs;

  const PcosScreeningResult({
    required this.riskLevel,
    required this.totalScore,
    required this.maxScore,
    required this.headline,
    required this.summary,
    required this.nextSteps,
    required this.disclaimer,
    this.confidencePercent,
    this.modelFile,
    this.inputs = const {},
  });

  Map<String, dynamic> toJson({String userId = 'usr-001'}) => {
    'user_id': userId,
    'jenis': 'pcos',
    'model_file': modelFile ?? 'model_ovulla_svm_linear.onnx',
    'inputs': inputs,
    'label': headline,
    'tingkat_risiko': riskLevel.name,
    'skor': totalScore,
    'skor_maks': maxScore,
    'confidence_percent': confidencePercent,
    'ringkasan': summary,
  };
}