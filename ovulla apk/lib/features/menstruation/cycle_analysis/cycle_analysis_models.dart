import 'dart:math' as math;

import 'package:ovulla/features/menstruation/my_cycle/my_cycle_home_section.dart';

class MainFocusInsight {
  final String title;
  final String badgeText;
  final bool isAlert;
  final String detailedExplanation;
  final String? secondarySubheading;
  final String? secondaryExplanation;

  const MainFocusInsight({
    required this.title,
    required this.badgeText,
    required this.isAlert,
    required this.detailedExplanation,
    this.secondarySubheading,
    this.secondaryExplanation,
  });
}

class SymptomPatternItem {
  final String symptomName;
  final int occurrenceCount;
  final String typicalTiming;
  final String causeExplanation;
  final String practicalSolution;

  const SymptomPatternItem({
    required this.symptomName,
    required this.occurrenceCount,
    required this.typicalTiming,
    required this.causeExplanation,
    required this.practicalSolution,
  });
}

class CycleHistoryAnalysisData {
  final List<CycleSummaryRecord> sixMonthCycles;
  final List<DateTime> periodDates;
  final bool hasThreeMonthData;
  final double? averageCycleDays;
  final int minCycleDays;
  final int maxCycleDays;
  final int irregularCycleCount;
  final int maxDelayDays;
  final bool isOverallNormal;
  final List<String> cycleDisruptions;
  final String chartEducationSummary;
  final List<MainFocusInsight> mainFocuses;
  final List<SymptomPatternItem> topSymptoms;

  const CycleHistoryAnalysisData({
    required this.sixMonthCycles,
    required this.periodDates,
    required this.hasThreeMonthData,
    required this.averageCycleDays,
    required this.minCycleDays,
    required this.maxCycleDays,
    required this.irregularCycleCount,
    required this.maxDelayDays,
    required this.isOverallNormal,
    required this.cycleDisruptions,
    required this.chartEducationSummary,
    required this.mainFocuses,
    required this.topSymptoms,
  });
}

class CycleHistoryAnalysisBuilder {
  static List<DateTime> extractPeriodDates(Map<String, dynamic>? data) {
    if (data == null) return const <DateTime>[];
    final List<DateTime> dates = <DateTime>[];

    void addRaw(dynamic raw) {
      if (raw is DateTime) {
        dates.add(DateTime(raw.year, raw.month, raw.day));
      } else if (raw is String) {
        final parsed = DateTime.tryParse(raw);
        if (parsed != null) {
          dates.add(DateTime(parsed.year, parsed.month, parsed.day));
        }
      }
    }

    for (final key in const ['lastPeriodDates', 'daftar_tanggal_haid']) {
      final rawList = data[key];
      if (rawList is List) {
        for (final item in rawList) {
          addRaw(item);
        }
      }
    }

    if (dates.isEmpty) {
      addRaw(data['lastPeriodDate'] ?? data['tanggal_haid_terakhir']);
    }

    final unique = <String, DateTime>{};
    for (final d in dates) {
      unique['${d.year}-${d.month}-${d.day}'] = d;
    }
    final sorted = unique.values.toList()..sort((a, b) => a.compareTo(b));
    return sorted;
  }

  static CycleHistoryAnalysisData build(
    Map<String, dynamic>? questionnaireData,
  ) {
    final List<DateTime> allDates = extractPeriodDates(questionnaireData);
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    // Batasi maksimal 6 tanggal/bulan terakhir sampai siklus saat ini
    final List<DateTime> recentDates = allDates.length > 6
        ? allDates.sublist(allDates.length - 6)
        : allDates;

    // Hitung durasi antar tanggal haid (jika belum ada haid berikutnya, terus berjalan sampai hari ini)
    final List<int> intervals = <int>[];
    for (int i = 0; i < recentDates.length; i++) {
      final DateTime start = recentDates[i];
      final DateTime end = (i + 1 < recentDates.length)
          ? recentDates[i + 1]
          : today;
      intervals.add(math.max(1, end.difference(start).inDays));
    }

    final List<CycleSummaryRecord> allCycles =
        MyCycleDataHelper.buildRecentCycles(questionnaireData);
    final List<CycleSummaryRecord> recentSix =
        allCycles.take(recentDates.length.clamp(0, 6)).toList().reversed.toList();

    // Cek kecukupan data >= 3 bulan (baik dari jumlah siklus maupun rentang bulan unik)
    final Set<String> uniqueMonths = allDates
        .map((d) => '${d.year}-${d.month}')
        .toSet();
    final bool hasThreeMonthData =
        allDates.length >= 3 || uniqueMonths.length >= 3;

    // Rata-rata siklus untuk hero: 0 -> null, 1 -> 28, 2-3 -> rata-rata user, >=4 -> rata-rata 3 siklus terakhir
    double? heroAvgCycle;
    if (allDates.length == 1) {
      heroAvgCycle = 28.0;
    } else if (allDates.length >= 2) {
      final List<int> allIntervals = <int>[];
      for (int i = 1; i < allDates.length; i++) {
        final diff = allDates[i].difference(allDates[i - 1]).inDays;
        if (diff > 0) allIntervals.add(diff);
      }
      if (allIntervals.isNotEmpty) {
        final source = allDates.length >= 4 && allIntervals.length >= 3
            ? allIntervals.sublist(allIntervals.length - 3)
            : allIntervals;
        final avg = source.reduce((a, b) => a + b) / source.length;
        heroAvgCycle = double.parse(avg.toStringAsFixed(1));
      } else {
        heroAvgCycle = 28.0;
      }
    }

    final List<int> completedIntervals = intervals.length > 1
        ? intervals.sublist(0, intervals.length - 1)
        : intervals;
    final int minCycle = completedIntervals.isEmpty
        ? (intervals.isEmpty ? 28 : intervals.first)
        : completedIntervals.reduce(math.min);
    final int maxCycle = completedIntervals.isEmpty
        ? (intervals.isEmpty ? 28 : intervals.first)
        : completedIntervals.reduce(math.max);

    int irregularCount = 0;
    int maxDelayDays = 0;
    final List<String> disruptions = <String>[];

    if (hasThreeMonthData && completedIntervals.isNotEmpty) {
      for (int i = 0; i < completedIntervals.length; i++) {
        final int d = completedIntervals[i];
        final bool outsideNormal = d < 21 || d > 35;
        final bool bigJump =
            i > 0 && (d - completedIntervals[i - 1]).abs() >= 4;
        if (outsideNormal || bigJump) irregularCount++;
        if (d > 35) maxDelayDays = math.max(maxDelayDays, d - 35);
      }

      if (completedIntervals.any((d) => d < 21)) {
        disruptions.add('Siklus pendek (< 21 hari)');
      }
      if (completedIntervals.any((d) => d > 35)) {
        disruptions.add('Siklus panjang / telat haid (> 35 hari)');
      }
      if (irregularCount > 0) {
        disruptions.add('Jarak antar siklus tidak konsisten');
      }
    }

    final painLevel = questionnaireData?['menstrualPainLevel']?.toString();
    if (hasThreeMonthData && (painLevel == 'severe' || painLevel == 'moderate')) {
      disruptions.add(
        painLevel == 'severe' ? 'Nyeri haid berat' : 'Kram haid mengganggu',
      );
    }

    final bool isOverallNormal = !hasThreeMonthData || disruptions.isEmpty;

    final String chartEducationSummary = !hasThreeMonthData
        ? 'Data siklusmu belum mencukupi 3 bulan. Catat tanggal haid berikutnya agar rata-rata siklus dan gangguan menstruasi dapat dianalisis lebih akurat.'
        : 'Rata-rata siklus acuanmu adalah ${heroAvgCycle?.toStringAsFixed(1) ?? '-'} hari (rentang $minCycle–$maxCycle hari). ${disruptions.isEmpty ? 'Tidak terdeteksi gangguan menstruasi menonjol.' : 'Terdeteksi: ${disruptions.join(', ')}.'}';

    final List<MainFocusInsight> focuses = <MainFocusInsight>[
      MainFocusInsight(
        title: '1. Durasi & Rata-rata Siklus',
        badgeText: !hasThreeMonthData
            ? 'Data < 3 bulan'
            : (disruptions.isEmpty ? 'Cenderung Normal' : 'Perlu Pantauan'),
        isAlert: hasThreeMonthData && disruptions.isNotEmpty,
        detailedExplanation: chartEducationSummary,
      ),
      MainFocusInsight(
        title: '2. Keteraturan Siklus',
        badgeText: !hasThreeMonthData
            ? 'Menunggu data'
            : (irregularCount == 0 ? 'Teratur' : '${irregularCount}x bervariasi'),
        isAlert: hasThreeMonthData && irregularCount > 0,
        detailedExplanation: !hasThreeMonthData
            ? 'Evaluasi keteraturan baru ditampilkan setelah memiliki minimal 3 bulan catatan haid.'
            : 'Terdapat $irregularCount kali variasi siklus pada catatan yang dianalisis.',
      ),
    ];

    final List<String> extractedSymptoms = _extractSymptomsFromData(
      questionnaireData,
    );
    final List<SymptomPatternItem> symptoms = _buildTopThreeSymptoms(
      extractedSymptoms,
    );

    return CycleHistoryAnalysisData(
      sixMonthCycles: recentSix,
      periodDates: recentDates,
      hasThreeMonthData: hasThreeMonthData,
      averageCycleDays: heroAvgCycle,
      minCycleDays: minCycle,
      maxCycleDays: maxCycle,
      irregularCycleCount: irregularCount,
      maxDelayDays: maxDelayDays,
      isOverallNormal: isOverallNormal,
      cycleDisruptions: disruptions,
      chartEducationSummary: chartEducationSummary,
      mainFocuses: focuses,
      topSymptoms: symptoms,
    );
  }

  static List<String> _extractSymptomsFromData(Map<String, dynamic>? data) {
    if (data == null) return const <String>[];
    final List<String> results = <String>[];
    for (final String key in const [
      'symptoms',
      'gejala',
      'recurring_symptoms',
      'selectedSymptoms',
      'keluhan',
    ]) {
      final dynamic raw = data[key];
      if (raw is List) {
        for (final dynamic item in raw) {
          final String? text = item?.toString().trim();
          if (text != null && text.isNotEmpty && !results.contains(text)) {
            results.add(text);
          }
        }
      }
    }
    return results;
  }

  static List<SymptomPatternItem> _buildTopThreeSymptoms(
    List<String> extracted,
  ) {
    final List<SymptomPatternItem> defaults = <SymptomPatternItem>[
      const SymptomPatternItem(
        symptomName: 'Kram Perut Bawah',
        occurrenceCount: 5,
        typicalTiming: '1–2 hari sebelum haid hingga hari ke-1–3.',
        causeExplanation: 'Kontraksi otot rahim akibat prostaglandin.',
        practicalSolution: 'Kompres hangat, hidrasi, dan peregangan ringan.',
      ),
      const SymptomPatternItem(
        symptomName: 'Kelelahan & Mudah Mengantuk',
        occurrenceCount: 4,
        typicalTiming: 'Fase luteal akhir dan awal menstruasi.',
        causeExplanation: 'Fluktuasi hormon dan potensi penurunan zat besi.',
        practicalSolution: 'Tidur cukup dan asupan zat besi seimbang.',
      ),
      const SymptomPatternItem(
        symptomName: 'Perubahan Suasana Hati',
        occurrenceCount: 4,
        typicalTiming: '4–7 hari sebelum haid.',
        causeExplanation: 'Dinamika hormon reproduksi dan stres.',
        practicalSolution: 'Istirahat mental dan aktivitas fisik ringan.',
      ),
    ];

    if (extracted.isEmpty) return defaults;
    return List<SymptomPatternItem>.generate(3, (index) {
      if (index < extracted.length) {
        final base = defaults[index];
        return SymptomPatternItem(
          symptomName: extracted[index],
          occurrenceCount: base.occurrenceCount,
          typicalTiming: base.typicalTiming,
          causeExplanation: base.causeExplanation,
          practicalSolution: base.practicalSolution,
        );
      }
      return defaults[index];
    });
  }
}