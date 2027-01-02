import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/ml/ovulla_ml_service.dart';
import 'package:ovulla/features/promil/pcos_screening/data/pcos_screening_data.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_question.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_screening_result.dart';
import 'package:ovulla/features/promil/pcos_screening/screens/pcos_screening_result_screen.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/bmi_step_widget.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/insomnia_step_widget.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/kista_step_widget.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/mood_step_widget.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/stres_step_widget.dart';

class PcosScreeningScreen extends StatefulWidget {
  final void Function(PcosScreeningResult result)? onSave;
  final String? homeRouteName;

  const PcosScreeningScreen({super.key, this.onSave, this.homeRouteName});

  @override
  State<PcosScreeningScreen> createState() => _PcosScreeningScreenState();
}

class _PcosScreeningScreenState extends State<PcosScreeningScreen> {
  int _currentIndex = 0;
  final Map<String, int> _answersByQuestionId = {};

  void _selectOption(String questionId, int score) {
    setState(() {
      _answersByQuestionId[questionId] = score;
    });
  }

  Future<void> _openResultScreen(PcosScreeningResult result) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PcosScreeningResultScreen(
          result: result,
          answersByQuestionId: Map<String, int>.from(_answersByQuestionId),
          onRestart: _restartScreening,
          onSave: widget.onSave,
          homeRouteName: widget.homeRouteName,
        ),
      ),
    );
  }

  Future<void> _goNext() async {
    final questions = PcosScreeningData.questions;
    final currentQuestion = questions[_currentIndex];
    if (!_answersByQuestionId.containsKey(currentQuestion.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: PcosStepPalette.navyInk,
          content: Text(
            'Pilih salah satu jawaban terlebih dahulu.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      );
      return;
    }

    if (_currentIndex < questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      final result = await OvullaMlService.instance.evaluatePcos(
        _answersByQuestionId,
      );
      if (!mounted) return;
      await _openResultScreen(result);
    }
  }

  void _goBack() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    } else {
      Navigator.pop(context);
    }
  }

  void _restartScreening() {
    setState(() {
      _currentIndex = 0;
      _answersByQuestionId.clear();
    });
  }

  Widget _buildStepWidget(PcosQuestion question) {
    final config = PcosStepConfig(
      question: question,
      selectedScore: _answersByQuestionId[question.id],
      onSelect: (score) => _selectOption(question.id, score),
      onSubmitted: _goNext,
    );

    return switch (question.id) {
      'bmi' => BmiStepWidget(key: ValueKey(question.id), base: config),
      'kista_ovarium' => KistaOvariumStepWidget(
        key: ValueKey(question.id),
        base: config,
      ),
      'mood_swing_haid' => MoodSwingStepWidget(
        key: ValueKey(question.id),
        base: config,
      ),
      'stres_mental' => StresMentalStepWidget(
        key: ValueKey(question.id),
        base: config,
      ),
      'insomnia' => InsomniaStepWidget(
        key: ValueKey(question.id),
        base: config,
      ),
      _ => BmiStepWidget(key: ValueKey(question.id), base: config),
    };
  }

  @override
  Widget build(BuildContext context) {
    final questions = PcosScreeningData.questions;
    final currentQuestion = questions[_currentIndex];

    return Scaffold(
      backgroundColor: PcosStepPalette.pinkAccent,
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
        title: Text(
          currentQuestion.category ?? 'Skrining Risiko PCOS',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: PcosStepPalette.pinkWaveBg,
        ),
        child: _buildQuestionView(
          currentQuestionIndex: _currentIndex,
          totalQuestions: questions.length,
          question: currentQuestion,
          onNext: _goNext,
        ),
      ),
    );
  }

  Widget _buildQuestionView({
    required int currentQuestionIndex,
    required int totalQuestions,
    required PcosQuestion question,
    required VoidCallback onNext,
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
                            ? PcosStepPalette.navyInk
                            : Colors.white.withValues(alpha: 0.45),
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
                color: PcosStepPalette.navyInk,
                height: 1.24,
              ),
            ),
            const Spacer(),
            _buildStepWidget(question),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: PcosStepPalette.navyInk,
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
                          ? 'Lihat Hasil Skrining'
                          : 'Lanjut',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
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