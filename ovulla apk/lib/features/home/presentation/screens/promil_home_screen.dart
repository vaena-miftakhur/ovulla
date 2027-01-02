import 'package:flutter/material.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/chatbot/ovulla_chatbot.dart';
import 'package:ovulla/features/contraception/daily_guide/data/pencegahan_daily_guidance_provider.dart';
import 'package:ovulla/features/contraception/daily_guide/widgets/pencegahan_daily_guidance_card.dart';
import 'package:ovulla/features/contraception/daily_guide/widgets/pregnancy_risk_detail_page.dart';
import 'package:ovulla/features/home/presentation/widgets/cycle_hero_header.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/pages/jadwal_promil_detail_page.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/jadwal_promil_card.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_screening_home_card.dart';
import 'package:ovulla/features/shared_features/articles/screens/article_list_screen.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class PromilHomeScreen extends StatefulWidget {
  final Map<String, dynamic>? questionnaireData;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onFertilityTap;
  final VoidCallback? onOpenLhSchedule;
  final VoidCallback? onOpenIntercourseSchedule;
  final VoidCallback? onOpenHcgSchedule;
  final String mascotAssetPath;

  const PromilHomeScreen({
    super.key,
    this.questionnaireData,
    this.onNotificationTap,
    this.onFertilityTap,
    this.onOpenLhSchedule,
    this.onOpenIntercourseSchedule,
    this.onOpenHcgSchedule,
    this.mascotAssetPath = 'assets/image/ovulla_mascot.png',
  });

  static const Color _navyBg = Color(0xFF4942E4);
  static const Color _sheetWhite = Color(0xFFFFFFFF);

  @override
  State<PromilHomeScreen> createState() => _PromilHomeScreenState();
}

class _PromilHomeScreenState extends State<PromilHomeScreen> {
  late DateTime _selectedDate;
  SpermaScreeningResult? _spermaResult;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    // Halaman ikut diperbarui saat tanggal haid di kalender berubah
    CycleDataStore.data.addListener(_onCycleChanged);
  }

  @override
  void dispose() {
    CycleDataStore.data.removeListener(_onCycleChanged);
    super.dispose();
  }

  void _onCycleChanged() {
    if (mounted) setState(() {});
  }

  /// Data terbaru dari kalender, atau isian kuesioner kalau belum ada.
  Map<String, dynamic>? get _cycleData =>
      CycleDataStore.data.value ?? widget.questionnaireData;

  DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  int _parseCycleDays(dynamic rawCycle) {
    if (rawCycle is int && rawCycle > 0) return rawCycle;
    final text = rawCycle?.toString() ?? '';
    if (text.contains('21-28')) return 28;
    if (text.contains('21')) return 21;
    if (text.contains('35')) return 35;
    return 28;
  }

  int _parsePeriodDays(dynamic rawPeriod) {
    if (rawPeriod is int && rawPeriod > 0) return rawPeriod;
    final text = rawPeriod?.toString() ?? '';
    if (text.contains('1-2')) return 2;
    if (text.contains('3-5')) return 4;
    if (text.contains('6-7')) return 7;
    if (text.contains('7')) return 7;
    return 5;
  }

  void _openJadwalDetail(
    BuildContext context, {
    required PromilScheduleData schedule,
    required int initialTabIndex,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JadwalPromilDetailPage(
          schedule: schedule,
          initialTabIndex: initialTabIndex,
        ),
      ),
    );
  }

  void _openDailyGuidanceDetail({
    required BuildContext context,
    required dynamic guidance,
    required int cycleDay,
    required int cycleLength,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PregnancyRiskDetailPage(
          guidance: guidance,
          cycleDay: cycleDay,
          cycleLength: cycleLength,
        ),
      ),
    );
  }

  void _openChatbot(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OvullaChatbotScreen(
          mascotWidget: OvullaMascotAvatar(
            size: 38,
            assetPath: widget.mascotAssetPath,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activeDate = _normalizeDate(_selectedDate);

    final cycleData = _cycleData;
    final rawLastPeriod = cycleData?['lastPeriodDate'] is DateTime
        ? cycleData!['lastPeriodDate'] as DateTime
        : today;
    final normalizedLastPeriod = _normalizeDate(rawLastPeriod);

    // Panjang siklus dihitung dengan aturan yang sama seperti kalender
    final cycleLength = cycleData != null
        ? MenstrualCycleRecord.fromQuestionnaire(cycleData).cycleLength
        : _parseCycleDays(null);
    final periodLength = _parsePeriodDays(cycleData?['periodDuration']);

    final diffDays = activeDate.difference(normalizedLastPeriod).inDays;
    final cycleDay = ((diffDays % cycleLength) + cycleLength) % cycleLength + 1;
    final ovulationDay = 14.clamp(10, cycleLength - 2);

    final guidance = PencegahanDailyGuidanceProvider.forCycleDay(
      cycleDay: cycleDay,
      cycleLength: cycleLength,
      periodLength: periodLength,
      ovulationDay: ovulationDay,
    );

    final promilSchedule = JadwalPromilCalculator.calculate(
      cycleStartDate: normalizedLastPeriod,
      cycleLength: cycleLength,
      periodLength: periodLength,
    );

    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Stack(
      children: [
        ColoredBox(
          // Sama dengan warna sheet, jadi biru tidak terlihat di bawah.
          color: PromilHomeScreen._sheetWhite,
          child: ScrollConfiguration(
            // matikan efek melar/glow saat mentok
            behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
            child: SingleChildScrollView(
              // berhenti pas di ujung, tidak memantul
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CycleHeroHeader(
                    mode: AppMode.promil,
                    questionnaireData: cycleData,
                    onFertilityTap: widget.onFertilityTap,
                    onNotificationTap: widget.onNotificationTap,
                    onDateSelected: (pickedDate) {
                      setState(() => _selectedDate = _normalizeDate(pickedDate));
                    },
                  ),
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: PromilHomeScreen._sheetWhite,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: PromilHomeScreen._navyBg.withValues(
                              alpha: 0.12,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 24, 18, 112),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _openDailyGuidanceDetail(
                                context: context,
                                guidance: guidance,
                                cycleDay: cycleDay,
                                cycleLength: cycleLength,
                              ),
                              child: PencegahanDailyGuidanceCard(
                                guidance: guidance,
                                cycleDay: cycleDay,
                                cycleLength: cycleLength,
                              ),
                            ),
                            const SizedBox(height: 18),
                            JadwalPromilCard(
                              schedule: promilSchedule,
                              onTap: () => _openJadwalDetail(
                                context,
                                schedule: promilSchedule,
                                initialTabIndex: 0,
                              ),
                              onIntercourseTap:
                                  widget.onOpenIntercourseSchedule ??
                                  () => _openJadwalDetail(
                                        context,
                                        schedule: promilSchedule,
                                        initialTabIndex: 0,
                                      ),
                              onPeakFertileTap: () => _openJadwalDetail(
                                context,
                                schedule: promilSchedule,
                                initialTabIndex: 0,
                              ),
                              onLhTestTap:
                                  widget.onOpenLhSchedule ??
                                  () => _openJadwalDetail(
                                        context,
                                        schedule: promilSchedule,
                                        initialTabIndex: 1,
                                      ),
                              onHcgTestTap:
                                  widget.onOpenHcgSchedule ??
                                  () => _openJadwalDetail(
                                        context,
                                        schedule: promilSchedule,
                                        initialTabIndex: 2,
                                      ),
                            ),
                            const SizedBox(height: 18),
                            SpermaScreeningHomeCard(
                              latestResult: _spermaResult,
                              onResultSaved: (result) =>
                                  setState(() => _spermaResult = result),
                            ),
                            const SizedBox(height: 18),
                            const WawasanUntukAndaCard(mode: AppMode.promil),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 20 + bottomInset,
          child: OvullaFloatingMascot(
            assetPath: widget.mascotAssetPath,
            onTap: () => _openChatbot(context),
          ),
        ),
      ],
    );
  }
}