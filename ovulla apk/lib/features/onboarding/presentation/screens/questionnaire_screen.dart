import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';
import 'package:ovulla/features/onboarding/presentation/widgets/question_step_widgets.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';
import 'package:ovulla/features/auth/data/questionnaire_repository.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  static const Color _textNavy = Color(0xFF1E3A5F);
  static const Color _brandPink = Color(0xFFFD36AB);

  final PageController _pageController = PageController();
  int _currentIndex = 0;

  late AppMode _selectedMode;
  bool _isInit = true;
  bool _isSubmitting = false;
  final _questionnaireRepository = QuestionnaireRepository();

  // Variabel Jawaban (5 pertanyaan utama)
  DateTime? _birthDate;
  List<DateTime> _lastPeriodDates = [];
  int? _periodDuration;
  String? _menstrualPainLevel;
  double? _heightCm;
  double? _weightKg;
  double? _bmiScore;
  String? _bmiCategory;

  static const int _totalSteps = 5;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final args = ModalRoute.of(context)?.settings.arguments;
      _selectedMode = args is AppMode ? args : AppMode.menstruasi;
      _isInit = false;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _formatIsoDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final bool isValid = _isCurrentStepValid();
    final bool isLastStep = _currentIndex == _totalSteps - 1;

    final Color buttonColor =
        isValid ? _brandPink : _brandPink.withValues(alpha: 0.25);
    final Color buttonTextColor =
        isValid ? Colors.white : _textNavy.withValues(alpha: 0.45);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: const Color(0xFFFFFBF2),
        child: SafeArea(
          child: Column(
            children: [
              // Header hanya tulisan "Ovulla"
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: _textNavy,
                        size: 18,
                      ),
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              if (_currentIndex > 0) {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              } else {
                                Navigator.pop(context);
                              }
                            },
                    ),
                    Expanded(
                      child: Text(
                        'Ovulla',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          color: _textNavy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // Garis progress terputus
              SegmentedProgressBar(
                currentStep: _currentIndex,
                totalSteps: _totalSteps,
              ),

              // Konten 5 pertanyaan utama
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  children: [
                    // STEP 1: Tanggal Lahir
                    BirthDateCardsStep(
                      title: 'Kapan tanggal lahirmu?',
                      subtitle:
                          'Gulir pilihan tanggal, bulan, dan tahun lahirmu.',
                      selectedDate: _birthDate,
                      minYear: 1950,
                      maxYear: now.year,
                      onDateChanged: (date) =>
                          setState(() => _birthDate = date),
                    ),

                    // STEP 2: Hari Terakhir Menstruasi (Bisa pilih hingga 2 tanggal per bulan)
                    PeriodCalendarStep(
                      title: 'Kapan hari terakhir menstruasimu?',
                      subtitle:
                          'Pilih tanggal hari pertama haid. Kamu bisa memilih hingga 2 tanggal dalam satu bulan jika mengalami haid dua kali.',
                      selectedDates: _lastPeriodDates,
                      onDatesChanged: (dates) =>
                          setState(() => _lastPeriodDates = dates),
                    ),

                    // STEP 3: Durasi Haid
                    NumberWheelStep(
                      title: 'Berapa lama durasi menstruasimu?',
                      subtitle:
                          'Gulir untuk memilih berapa hari darah haid biasanya keluar (3–14 hari).',
                      minValue: 3,
                      maxValue: 14,
                      selectedValue: _periodDuration,
                      unitLabel: 'hari',
                      onChanged: (val) => setState(() => _periodDuration = val),
                    ),

                    // STEP 4: Intensitas Kram / Nyeri Perut Menstruasi
                    MenstrualPainStep(
                      title:
                          'Apakah kamu sering mengalami sakit atau kram perut saat menstruasi?',
                      subtitle:
                          'Pilih tingkat keluhan yang paling menggambarkan kondisimu saat haid.',
                      selectedLevel: _menstrualPainLevel,
                      onChanged: (val) =>
                          setState(() => _menstrualPainLevel = val),
                    ),

                    // STEP 5: Input Tinggi & Berat Badan (Hitung BMI otomatis)
                    BmiInputStep(
                      title: 'Berapa tinggi dan berat badanmu saat ini?',
                      subtitle:
                          'Data ini membantu Ovulla menghitung Indeks Massa Tubuh (BMI) yang memengaruhi keseimbangan hormon siklusmu.',
                      initialHeightCm: _heightCm,
                      initialWeightKg: _weightKg,
                      onChanged: (heightCm, weightKg, bmi, category) {
                        setState(() {
                          _heightCm = heightCm;
                          _weightKg = weightKg;
                          _bmiScore = bmi;
                          _bmiCategory = category;
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Tombol Bawah
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      disabledBackgroundColor: _brandPink.withValues(alpha: 0.2),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26),
                      ),
                    ),
                    onPressed: (isValid && !_isSubmitting)
                        ? _onNextPressed
                        : null,
                    child: (isLastStep && _isSubmitting)
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            isLastStep ? 'Selesai' : 'Lanjut',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: buttonTextColor,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isCurrentStepValid() {
    if (_currentIndex == 0) return _birthDate != null;
    if (_currentIndex == 1) return _lastPeriodDates.isNotEmpty;
    if (_currentIndex == 2) return _periodDuration != null;
    if (_currentIndex == 3) return _menstrualPainLevel != null;
    if (_currentIndex == 4) {
      return _heightCm != null &&
          _weightKg != null &&
          _bmiScore != null &&
          _bmiScore! > 0;
    }
    return true;
  }

    Future<void> _onNextPressed() async {
    if (_isSubmitting) return;

    if (_currentIndex < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final sortedDates = [..._lastPeriodDates]..sort();

    final userQuestionnaireData = <String, dynamic>{
      'mode': _selectedMode,
      'mode_aktif': _selectedMode.apiValue,
      'birthDate': _birthDate,
      'tanggal_lahir': _formatIsoDate(_birthDate!),
      'lastPeriodDate': sortedDates.last,
      'lastPeriodDates': sortedDates,
      'tanggal_haid_terakhir': _formatIsoDate(sortedDates.last),
      'daftar_tanggal_haid': sortedDates.map(_formatIsoDate).toList(),
      'periodDuration': _periodDuration,
      'durasi_haid': _periodDuration,
      'menstrualPainLevel': _menstrualPainLevel,
      'tingkat_nyeri_haid': _menstrualPainLevel,
      'heightCm': _heightCm,
      'tinggi_badan_cm': _heightCm,
      'weightKg': _weightKg,
      'berat_badan_kg': _weightKg,
      'bmi': _bmiScore,
      'kategori_bmi': _bmiCategory,
    };

    try {
      await _questionnaireRepository.save(userQuestionnaireData);
      await ModeRepository().selectUserMode(
        _selectedMode,
        modeId: _selectedMode == AppMode.promil ? 1 : 3,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
      return;
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }

    if (!mounted) return;

    // Disimpan supaya kalender dan halaman detail memakai data yang sama
    CycleDataStore.data.value = Map<String, dynamic>.of(userQuestionnaireData);

    Navigator.pushNamedAndRemoveUntil(
      context,
      _selectedMode == AppMode.promil ? '/home-promil' : '/home-siklus',
      (route) => false,
      arguments: userQuestionnaireData,
    );
  }
}