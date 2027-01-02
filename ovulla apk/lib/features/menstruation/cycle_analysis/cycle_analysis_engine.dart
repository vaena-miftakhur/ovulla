// lib/features/menstruation/cycle_analysis/cycle_analysis_engine.dart
//
// Satu sumber logika untuk menghitung & menganalisis siklus menstruasi.
// Dipakai bersama oleh:
//  - CycleHistoryAnalysisInviteCard (shortcut card di Home)
//  - CycleHistoryAnalysisScreen (halaman detail analisis)
// supaya angka yang ditampilkan di kedua tempat selalu SAMA (satu sumber data).
//
// Referensi ambang batas medis yang dipakai (disarikan, bukan kutipan langsung):
//  - Frekuensi siklus normal umum dipakai: 21-35 hari (ACOG / Cleveland Clinic / NICHD).
//  - Tidak haid >= 90 hari (di luar hamil/menyusui) => indikasi amenore (ACOG).
//  - Siklus < 21 hari => indikasi polimenore (NICHD).
//  - Siklus > 35 hari => indikasi oligomenore (NICHD).
//  - Selisih siklus terpendek-terpanjang > 7-9 hari => dianggap tidak teratur (FIGO / Merck Manual).
//  - Lama haid normal <= 8 hari, lebih dari itu => haid memanjang (Merck Manual / FIGO).
// Catatan: ini gambaran edukatif umum, bukan diagnosis individual.

import 'dart:math' as math;

class CycleBarPoint {
  final String monthLabel;
  final int year;
  final int value; // panjang siklus dalam hari
  final DateTime startDate;
  final DateTime? nextDate;
  final bool isLatest; // true = siklus masih berjalan (belum ada tanggal haid berikutnya)

  const CycleBarPoint({
    required this.monthLabel,
    required this.year,
    required this.value,
    required this.startDate,
    required this.nextDate,
    required this.isLatest,
  });
}

class DisruptionIndication {
  final String label;
  final String reason;
  final List<String> causes;
  final String suggestion;

  const DisruptionIndication({
    required this.label,
    required this.reason,
    required this.causes,
    required this.suggestion,
  });
}

class CycleAnalysisResult {
  final List<CycleBarPoint> bars;
  final bool hasEnoughData;
  final bool isDemo;
  final int? shortestDays;
  final int? averageDays;
  final int? longestDays;
  final int? periodDurationDays;
  final List<DisruptionIndication> disruptions;

  const CycleAnalysisResult({
    required this.bars,
    required this.hasEnoughData,
    required this.isDemo,
    required this.shortestDays,
    required this.averageDays,
    required this.longestDays,
    required this.periodDurationDays,
    required this.disruptions,
  });

  bool get isRegularOverall =>
      disruptions.isEmpty &&
      averageDays != null &&
      averageDays! >= 21 &&
      averageDays! <= 35;
}

class _DisruptionCatalogEntry {
  final List<String> causes;
  final String suggestion;
  const _DisruptionCatalogEntry(this.causes, this.suggestion);
}

class CycleAnalysisEngine {
  CycleAnalysisEngine._();

  static const int maxCyclePoints = 6;

  static const List<String> _shortMonthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const Map<String, _DisruptionCatalogEntry> _catalog = {
    'Amenore': _DisruptionCatalogEntry(
      [
        'Stres berat atau perubahan berat badan yang drastis',
        'Gangguan hormon seperti PCOS atau gangguan tiroid',
        'Olahraga dengan intensitas sangat tinggi',
      ],
      'Jika sudah tidak haid sekitar 3 bulan dan bukan karena hamil/menyusui, sebaiknya periksa ke dokter kandungan.',
    ),
    'Oligomenore': _DisruptionCatalogEntry(
      [
        'Sindrom ovarium polikistik (PCOS)',
        'Berat badan terlalu rendah/tinggi atau olahraga berat',
        'Gangguan tiroid atau hormon prolaktin berlebih',
      ],
      'Jaga berat badan ideal dan kelola stres; periksa ke dokter bila berulang tiap bulan.',
    ),
    'Polimenore': _DisruptionCatalogEntry(
      [
        'Ketidakseimbangan hormon reproduksi',
        'Stres atau perubahan pola hidup',
        'Bisa juga tanda awal masa perimenopause',
      ],
      'Catat polanya beberapa bulan ke depan dan konsultasikan bila terus berulang.',
    ),
    'Siklus tidak teratur': _DisruptionCatalogEntry(
      [
        'Stres atau kurang tidur',
        'Perubahan berat badan atau pola makan',
        'Efek samping KB hormonal',
      ],
      'Coba jaga pola hidup tetap stabil selama 2-3 siklus ke depan, lalu evaluasi ulang.',
    ),
    'Haid memanjang': _DisruptionCatalogEntry(
      [
        'Ketidakseimbangan hormon',
        'Miom atau polip rahim',
        'Gangguan pembekuan darah',
      ],
      'Jika berulang atau darah sangat banyak, sebaiknya periksakan ke dokter kandungan.',
    ),
    'Dismenore sedang': _DisruptionCatalogEntry(
      [
        'Kontraksi rahim akibat kadar prostaglandin tinggi (hal umum)',
        'Faktor penyerta: stres, kurang aktivitas fisik',
      ],
      'Kompres hangat di perut dan olahraga ringan bisa membantu meredakan nyeri.',
    ),
    'Dismenore berat': _DisruptionCatalogEntry(
      [
        'Bisa terkait endometriosis atau miom',
        'Pada sebagian kasus terkait infeksi panggul',
      ],
      'Jika nyeri sangat mengganggu aktivitas harian, sebaiknya konsultasi ke dokter kandungan.',
    ),
  };

  static DateTime _normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Ambil tanggal hari-pertama-haid dari data kuisioner (yang juga diperbarui
  /// oleh layar Kalender lewat onCycleDataUpdated), maksimal [maxCyclePoints]
  /// tanggal terbaru.
  static List<DateTime> extractPeriodDates(Map<String, dynamic>? data) {
    if (data == null) return const <DateTime>[];
    final List<DateTime> rawDates = <DateTime>[];

    void addRaw(dynamic raw) {
      if (raw is DateTime) {
        rawDates.add(_normalizeDate(raw));
      } else if (raw is String) {
        final parsed = DateTime.tryParse(raw);
        if (parsed != null) rawDates.add(_normalizeDate(parsed));
      }
    }

    for (final key in const ['lastPeriodDates', 'daftar_tanggal_haid']) {
      final list = data[key];
      if (list is List) {
        for (final item in list) {
          addRaw(item);
        }
      }
    }

    if (rawDates.isEmpty) {
      addRaw(data['lastPeriodDate'] ?? data['tanggal_haid_terakhir']);
    }

    final unique = <String, DateTime>{};
    for (final d in rawDates) {
      unique['${d.year}-${d.month}-${d.day}'] = d;
    }

    final sorted = unique.values.toList()..sort((a, b) => a.compareTo(b));
    return sorted.length > maxCyclePoints
        ? sorted.sublist(sorted.length - maxCyclePoints)
        : sorted;
  }

  static int? parsePeriodDuration(Map<String, dynamic>? data) {
    if (data == null) return null;
    final raw = data['periodDuration'] ?? data['durasi_haid'];
    if (raw is int && raw > 0) return raw;
    final match = RegExp(r'\d+').firstMatch(raw?.toString() ?? '');
    if (match != null) return int.tryParse(match.group(0)!);
    return null;
  }

  static bool _hasEnoughHistory(List<DateTime> dates) {
    if (dates.length >= 3) return true;
    final uniqueMonths = dates.map((d) => '${d.year}-${d.month}').toSet();
    return uniqueMonths.length >= 3;
  }

  static List<CycleBarPoint> _buildBars(List<DateTime> dates) {
    if (dates.isEmpty) return const <CycleBarPoint>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(dates.length, (index) {
      final DateTime start = dates[index];
      final bool hasNext = index + 1 < dates.length;
      final DateTime end = hasNext ? dates[index + 1] : today;
      final int daysValue = math.max(1, end.difference(start).inDays);
      final String monthLabel = _shortMonthsId[(start.month - 1).clamp(0, 11)];

      return CycleBarPoint(
        monthLabel: monthLabel,
        year: start.year,
        value: daysValue,
        startDate: start,
        nextDate: hasNext ? end : null,
        isLatest: !hasNext,
      );
    });
  }

  static DisruptionIndication _fromCatalog(String label, String reason) {
    final entry = _catalog[label]!;
    return DisruptionIndication(
      label: label,
      reason: reason,
      causes: entry.causes,
      suggestion: entry.suggestion,
    );
  }

  static List<DisruptionIndication> _detectDisruptions(
    List<CycleBarPoint> bars,
    Map<String, dynamic>? data,
  ) {
    final completed = bars.where((b) => !b.isLatest).toList();
    final ongoing = bars.where((b) => b.isLatest).toList();
    final result = <DisruptionIndication>[];

    if (ongoing.any((b) => b.value >= 90)) {
      final o = ongoing.firstWhere((b) => b.value >= 90);
      result.add(_fromCatalog(
        'Amenore',
        'Belum haid lagi selama ${o.value} hari sejak siklus terakhir.',
      ));
    }

    final longCycles = completed.where((b) => b.value > 35).toList();
    if (longCycles.isNotEmpty) {
      final desc =
          longCycles.map((b) => '${b.monthLabel} (${b.value} hari)').join(' dan ');
      result.add(_fromCatalog(
        'Oligomenore',
        '$desc tergolong siklus panjang (lebih dari 35 hari).',
      ));
    }

    final shortCycles = completed.where((b) => b.value < 21).toList();
    if (shortCycles.isNotEmpty) {
      final desc = shortCycles
          .map((b) => '${b.monthLabel} (${b.value} hari)')
          .join(' dan ');
      result.add(_fromCatalog(
        'Polimenore',
        '$desc tergolong siklus pendek (kurang dari 21 hari).',
      ));
    }

    int jumps = 0;
    for (int i = 1; i < completed.length; i++) {
      if ((completed[i].value - completed[i - 1].value).abs() >= 7) jumps++;
    }
    if (jumps > 0 && completed.length >= 2) {
      final values = completed.map((b) => b.value).toList()..sort();
      result.add(_fromCatalog(
        'Siklus tidak teratur',
        'Selisih siklus terpendek (${values.first} hari) dan terpanjang (${values.last} hari) lebih dari batas wajar 7-9 hari.',
      ));
    }

    final periodDays = parsePeriodDuration(data);
    if (periodDays != null && periodDays > 8) {
      result.add(_fromCatalog(
        'Haid memanjang',
        'Durasi haid tercatat $periodDays hari, lebih dari batas wajar 8 hari.',
      ));
    }

    final painLevel = data?['menstrualPainLevel']?.toString();
    if (painLevel == 'severe') {
      result.add(_fromCatalog(
        'Dismenore berat',
        'Kamu melaporkan nyeri haid tingkat berat.',
      ));
    } else if (painLevel == 'moderate') {
      result.add(_fromCatalog(
        'Dismenore sedang',
        'Kamu melaporkan kram/nyeri haid tingkat sedang.',
      ));
    }

    return result;
  }

  /// Fungsi utama: satu tempat yang dipakai Home card & halaman detail.
  static CycleAnalysisResult analyze(Map<String, dynamic>? questionnaireData) {
    final dates = extractPeriodDates(questionnaireData);
    final hasEnoughData = _hasEnoughHistory(dates);

    if (!hasEnoughData) {
      return _demoResult();
    }

    final bars = _buildBars(dates);
    final completed = bars.where((b) => !b.isLatest).toList();
    final completedValues = completed.map((b) => b.value).toList();

    int? shortest, longest, average;
    if (completedValues.isNotEmpty) {
      shortest = completedValues.reduce(math.min);
      longest = completedValues.reduce(math.max);
      average =
          (completedValues.reduce((a, b) => a + b) / completedValues.length)
              .round();
    }

    final disruptions = _detectDisruptions(bars, questionnaireData);

    return CycleAnalysisResult(
      bars: bars,
      hasEnoughData: true,
      isDemo: false,
      shortestDays: shortest,
      averageDays: average,
      longestDays: longest,
      periodDurationDays: parsePeriodDuration(questionnaireData),
      disruptions: disruptions,
    );
  }

  /// Data contoh dipakai saat riwayat siklus pengguna belum cukup (< 3 bulan).
  /// Sengaja dibuat bervariasi (ada 2 siklus di luar rentang normal) supaya
  /// ilustrasi kartu "Kesimpulan Pola Siklus" tetap informatif sebagai contoh.
  static CycleAnalysisResult _demoResult() {
    final now = DateTime.now();
    const demoValues = [26, 29, 31, 38, 30, 36]; // hari, 6 siklus contoh
    final bars = List.generate(demoValues.length, (i) {
      final monthDate = DateTime(now.year, now.month - (demoValues.length - 1 - i), 1);
      final start = DateTime(monthDate.year, monthDate.month, 5);
      final end = start.add(Duration(days: demoValues[i]));
      return CycleBarPoint(
        monthLabel: _shortMonthsId[(monthDate.month - 1).clamp(0, 11)],
        year: monthDate.year,
        value: demoValues[i],
        startDate: start,
        nextDate: end,
        isLatest: false,
      );
    });

    final values = bars.map((b) => b.value).toList();
    final shortest = values.reduce(math.min);
    final longest = values.reduce(math.max);
    final average = (values.reduce((a, b) => a + b) / values.length).round();

    final disruptions = _detectDisruptions(bars, const {
      'periodDuration': 5,
      'menstrualPainLevel': 'mild',
    });

    return CycleAnalysisResult(
      bars: bars,
      hasEnoughData: false,
      isDemo: true,
      shortestDays: shortest,
      averageDays: average,
      longestDays: longest,
      periodDurationDays: 5,
      disruptions: disruptions,
    );
  }
}