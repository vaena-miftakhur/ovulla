import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:ovulla/core/ml/ovulla_onnx_runtime.dart';
import 'package:ovulla/features/promil/pcos_screening/data/pcos_screening_data.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_screening_result.dart';
import 'package:ovulla/features/promil/sperma_screening/data/sperma_screening_data.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';

/// Konfigurasi StandardScaler untuk masing-masing model ONNX.
/// Kedua file `.onnx` dari `ovulla admin/src/assets/` dilatih dengan data yang
/// sudah dinormalisasi (`(x - mean) / scale`), tetapi scaler tidak ikut di-export.
///
/// Isi `mean` dan `scale` dari notebook training (`scaler.mean_.tolist()` dan
/// `scaler.scale_.tolist()`) lalu set `isConfigured = true` agar prediksi ONNX
/// berjalan penuh pada skala fitur asli.
class OvullaFeatureScaler {
  final List<double> mean;
  final List<double> scale;
  final bool isConfigured;

  const OvullaFeatureScaler({
    required this.mean,
    required this.scale,
    this.isConfigured = false,
  });

  List<double> transform(List<double> raw) {
    if (!isConfigured || mean.length != raw.length || scale.length != raw.length) {
      return raw;
    }
    return List<double>.generate(raw.length, (i) {
      final s = scale[i] == 0 ? 1.0 : scale[i];
      return (raw[i] - mean[i]) / s;
    });
  }
}

class OvullaMlService {
  OvullaMlService._();
  static final OvullaMlService instance = OvullaMlService._();

  static const String pcosModelAsset =
      'assets/models/model_ovulla_svm_linear.onnx';
  static const String fertilityModelAsset =
      'assets/models/model_fertility_rf.onnx';

  /// Urutan fitur sama dengan `shared/ovulla_seed_data.json` & Admin `mlServices.ts`.
  static const List<String> pcosFeatureKeys = [
    'kista_ovarium',
    'mood_swing_haid',
    'stres_mental',
    'insomnia',
    'bmi',
  ];

  static const List<String> fertilityFeatureKeys = [
    'usia_pria',
    'bmi_pria',
    'tingkat_stres',
    'kualitas_tidur',
    'pria_merokok',
    'pria_alkohol',
    'pria_olahraga',
  ];

  /// TODO: Tempel `mean_` & `scale_` asli dari training Colab, lalu ubah `isConfigured: true`.
  static const OvullaFeatureScaler pcosScaler = OvullaFeatureScaler(
    mean: [0, 0, 0, 0, 0],
    scale: [1, 1, 1, 1, 1],
    isConfigured: false,
  );

  static const OvullaFeatureScaler fertilityScaler = OvullaFeatureScaler(
    mean: [0, 0, 0, 0, 0, 0, 0],
    scale: [1, 1, 1, 1, 1, 1, 1],
    isConfigured: false,
  );

  OnnxLinearSvmModel? _pcosModel;
  OnnxTreeEnsembleModel? _fertilityModel;

  bool get isPcosModelLoaded => _pcosModel != null;
  bool get isFertilityModelLoaded => _fertilityModel != null;

  Future<OnnxLinearSvmModel?> loadPcosModel() async {
    if (_pcosModel != null) return _pcosModel;
    try {
      final data = await rootBundle.load(pcosModelAsset);
      _pcosModel = OnnxLinearSvmModel.fromBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (e) {
      debugPrint('Gagal memuat model PCOS ONNX: $e');
    }
    return _pcosModel;
  }

  Future<OnnxTreeEnsembleModel?> loadFertilityModel() async {
    if (_fertilityModel != null) return _fertilityModel;
    try {
      final data = await rootBundle.load(fertilityModelAsset);
      _fertilityModel = OnnxTreeEnsembleModel.fromBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (e) {
      debugPrint('Gagal memuat model Fertility ONNX: $e');
    }
    return _fertilityModel;
  }

  Future<void> warmup() async {
    await Future.wait([loadPcosModel(), loadFertilityModel()]);
  }

  /// Evaluasi skrining PCOS menggunakan model ONNX tertanam.
  /// Jika scaler belum diisi (`pcosScaler.isConfigured == false`), model tetap
  /// dimuat/divalidasi dan hasil memakai rule-based fallback agar tidak bias.
  Future<PcosScreeningResult> evaluatePcos(Map<String, int> answers) async {
    final fallback = PcosScreeningData.evaluate(answers);
    final model = await loadPcosModel();
    if (model == null || !pcosScaler.isConfigured) {
      return fallback;
    }

    try {
      final rawVector = pcosFeatureKeys
          .map((key) => (answers[key] ?? 0).toDouble())
          .toList();
      final scaledVector = pcosScaler.transform(rawVector);
      final pred = model.predict(scaledVector);
      final isRisky = pred.label == 1;
      final confidencePct = pred.confidence * 100.0;

      return PcosScreeningResult(
        riskLevel: isRisky ? PcosRiskLevel.tinggi : PcosRiskLevel.rendah,
        totalScore: fallback.totalScore,
        maxScore: fallback.maxScore,
        headline: isRisky
            ? 'Beresiko (Perlu Evaluasi Lanjutan)'
            : 'Risiko Rendah',
        summary: fallback.summary,
        nextSteps: fallback.nextSteps,
        disclaimer: fallback.disclaimer,
        confidencePercent: confidencePct,
        modelFile: pcosModelAsset.split('/').last,
        inputs: {
          for (final k in pcosFeatureKeys) k: answers[k] ?? 0,
        },
      );
    } catch (e) {
      debugPrint('Fallback rule-based PCOS karena error inferensi ONNX: $e');
      return fallback;
    }
  }

  /// Evaluasi skrining Kesuburan/Sperma menggunakan model ONNX tertanam.
  /// Jika scaler belum diisi (`fertilityScaler.isConfigured == false`), model tetap
  /// dimuat/divalidasi dan hasil memakai rule-based fallback agar tidak bias.
  Future<SpermaScreeningResult> evaluateFertility(
    Map<String, double> values,
  ) async {
    final fallback = SpermaScreeningData.evaluateFromValues(values);
    final model = await loadFertilityModel();
    if (model == null || !fertilityScaler.isConfigured) {
      return fallback;
    }

    try {
      final rawVector =
          fertilityFeatureKeys.map((key) => values[key] ?? 0.0).toList();
      final scaledVector = fertilityScaler.transform(rawVector);
      final pred = model.predict(scaledVector);
      final isRisky = pred.label == 1;
      final confidencePct = pred.confidence * 100.0;

      return SpermaScreeningResult(
        riskLevel: isRisky ? SpermaRiskLevel.tinggi : SpermaRiskLevel.rendah,
        totalScore: fallback.totalScore,
        maxScore: fallback.maxScore,
        headline: isRisky
            ? 'Beresiko (Potensi Gangguan Sperma)'
            : 'Normal (Potensi Subur)',
        summary: fallback.summary,
        nextSteps: fallback.nextSteps,
        disclaimer: fallback.disclaimer,
        confidencePercent: confidencePct,
        modelFile: fertilityModelAsset.split('/').last,
        inputs: {
          for (final k in fertilityFeatureKeys) k: values[k] ?? 0.0,
        },
      );
    } catch (e) {
      debugPrint('Fallback rule-based Fertility karena error inferensi ONNX: $e');
      return fallback;
    }
  }
}
