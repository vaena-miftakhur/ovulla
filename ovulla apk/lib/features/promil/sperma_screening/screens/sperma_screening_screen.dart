import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/ml/ovulla_ml_service.dart';
import 'package:ovulla/features/promil/sperma_screening/data/sperma_screening_data.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_question.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';
import 'package:ovulla/features/promil/sperma_screening/screens/sperma_screening_result_screen.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/alkohol_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/bmi_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/merokok_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/olahraga_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/stres_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/tidur_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/trauma_step_widget.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/usia_step_widget.dart';

class SpermaScreeningScreen extends StatefulWidget {
  const SpermaScreeningScreen({super.key});

  @override
  State<SpermaScreeningScreen> createState() => _SpermaScreeningScreenState();
}

class _SpermaScreeningScreenState extends State<SpermaScreeningScreen> {
  int _currentIndex = 0;
  int _pickerNonce = 0;
  final Map<String, double> _numericValuesById = {};

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpermaStepPalette.navySurface,
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  double _defaultValueFor(SpermaQuestion q) {
    return switch (q.id) {
      'usia_pria' => 30,
      'bmi_pria' => 23.5,
      'tingkat_stres' => 5,
      'kualitas_tidur' => 7,
      'pria_merokok' => 0,
      'pria_alkohol' => 0,
      'pria_olahraga' => 1,
      'pria_trauma' => 0,
      _ => q.minValue,
    };
  }

  Future<void> _openResultScreen(SpermaScreeningResult result) async {
    final payload = await Navigator.push<SpermaScreeningResult>(
      context,
      MaterialPageRoute(
        builder: (_) => SpermaScreeningResultScreen(
          result: result,
          inputs: Map<String, double>.from(_numericValuesById),
          confidencePercent: result.confidencePercent,
          onRestart: _restartScreening,
        ),
      ),
    );

    if (!mounted || payload == null) return;
    Navigator.pop(context, payload);
  }

  Future<void> _goNext() async {
    final questions = SpermaScreeningData.questions;
    final currentQuestion = questions[_currentIndex];

    // Pertanyaan ya/tidak harus dijawab, jangan otomatis dianggap "Tidak".
    if (currentQuestion.id == 'pria_trauma' &&
        !_numericValuesById.containsKey(currentQuestion.id)) {
      _showErrorSnackBar('Pilih Ya atau Tidak terlebih dahulu.');
      return;
    }

    final value =
        _numericValuesById[currentQuestion.id] ??
        _defaultValueFor(currentQuestion);

    if (currentQuestion.inputType == ScreeningInputType.integer &&
        value != value.roundToDouble()) {
      _showErrorSnackBar('Masukkan bilangan bulat (contoh: 0, 1, 2, 34).');
      return;
    }

    if (value < currentQuestion.minValue || value > currentQuestion.maxValue) {
      final minText =
          currentQuestion.minValue == currentQuestion.minValue.roundToDouble()
          ? currentQuestion.minValue.toInt().toString()
          : currentQuestion.minValue.toString();
      final maxText =
          currentQuestion.maxValue == currentQuestion.maxValue.roundToDouble()
          ? currentQuestion.maxValue.toInt().toString()
          : currentQuestion.maxValue.toString();
      _showErrorSnackBar('Masukkan nilai antara $minText hingga $maxText.');
      return;
    }

    _numericValuesById[currentQuestion.id] = value;

    if (_currentIndex < questions.length - 1) {
      setState(() {
        _currentIndex++;
        _pickerNonce++;
      });
    } else {
      final result = await OvullaMlService.instance.evaluateFertility(
        _numericValuesById,
      );
      if (!mounted) return;
      await _openResultScreen(result);
    }
  }

  void _goBack() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _pickerNonce++;
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _restartScreening() {
    setState(() {
      _currentIndex = 0;
      _pickerNonce++;
      _numericValuesById.clear();
    });
  }

  Widget _buildStepWidget(SpermaQuestion question) {
    final stepKey = ValueKey('${question.id}_$_pickerNonce');
    final config = SpermaStepConfig(
      question: question,
      value: _numericValuesById[question.id],
      onChanged: (v) => setState(() => _numericValuesById[question.id] = v),
      onSubmitted: _goNext,
    );

    return switch (question.id) {
      'usia_pria' => UsiaStepWidget(key: stepKey, base: config),
      'bmi_pria' => BmiStepWidget(key: stepKey, base: config),
      'tingkat_stres' => StresStepWidget(key: stepKey, base: config),
      'kualitas_tidur' => TidurStepWidget(key: stepKey, base: config),
      'pria_merokok' => MerokokStepWidget(key: stepKey, base: config),
      'pria_alkohol' => AlkoholStepWidget(key: stepKey, base: config),
      'pria_olahraga' => OlahragaStepWidget(key: stepKey, base: config),
      'pria_trauma' => TraumaStepWidget(key: stepKey, base: config),
      _ => UsiaStepWidget(key: stepKey, base: config),
    };
  }

  @override
  Widget build(BuildContext context) {
    final questions = SpermaScreeningData.questions;
    final currentQuestion = questions[_currentIndex];

    return Scaffold(
      backgroundColor: SpermaStepPalette.skyDeep,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.white,
        centerTitle: true,
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 22),
          child: Center(
            child: Semantics(
              button: true,
              label: 'Kembali',
              child: GestureDetector(
                onTap: _goBack,
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            currentQuestion.category ?? 'Skrining',
            key: ValueKey(currentQuestion.id),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: SpermaStepPalette.skyWaveBg),
        child: _buildQuestionView(
          currentQuestionIndex: _currentIndex,
          totalQuestions: questions.length,
          question: currentQuestion,
        ),
      ),
    );
  }

  Widget _buildQuestionView({
    required int currentQuestionIndex,
    required int totalQuestions,
    required SpermaQuestion question,
  }) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
        child: Column(
          children: [
            Row(
              children: [
                for (var i = 0; i < totalQuestions; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                      height: 6,
                      margin: EdgeInsets.only(
                        right: i == totalQuestions - 1 ? 0 : 4,
                      ),
                      decoration: BoxDecoration(
                        color: i <= currentQuestionIndex
                            ? SpermaStepPalette.pinkAccent
                            : Colors.white.withValues(alpha: 0.48),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              question.question,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: SpermaStepPalette.navyInk,
                height: 1.24,
              ),
            ),
            if (question.helperText != null || question.unitLabel != null) ...[
              const SizedBox(height: 8),
              Text(
                question.unitLabel != null && question.helperText != null
                    ? '${question.unitLabel!} · ${question.helperText!}'
                    : (question.helperText ?? question.unitLabel!),
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: SpermaStepPalette.slateBody,
                  height: 1.35,
                ),
              ),
            ],
            const Spacer(),
            _buildStepWidget(question),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _goNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: SpermaStepPalette.pinkAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      currentQuestionIndex == totalQuestions - 1
                          ? 'Lihat Hasil'
                          : 'Lanjut',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}