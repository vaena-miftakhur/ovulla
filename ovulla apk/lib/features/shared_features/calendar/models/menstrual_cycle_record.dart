import 'package:flutter/foundation.dart';

/// Satu tempat data siklus yang dipakai bersama oleh kuesioner, kalender,
/// dan halaman detail. Tersimpan selama aplikasi terbuka.
class CycleDataStore {
  static final ValueNotifier<Map<String, dynamic>?> data =
      ValueNotifier<Map<String, dynamic>?>(null);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// Menambah tanggal hari pertama haid dari kalender ke data kuesioner.
  static Map<String, dynamic> addPeriodStart(
    Map<String, dynamic>? base,
    DateTime start,
    int periodDuration,
  ) {
    final day = MenstrualCycleRecord.normalizeDate(start);
    final starts = MenstrualCycleRecord.periodStartsOf(base)
      // Selisih di bawah 10 hari dianggap koreksi tanggal, bukan haid baru
      ..removeWhere((d) => d.difference(day).inDays.abs() < 10)
      ..add(day)
      ..sort();

    final updated = <String, dynamic>{
      ...?base,
      'lastPeriodDate': starts.last,
      'lastPeriodDates': starts,
      'tanggal_haid_terakhir': _iso(starts.last),
      'daftar_tanggal_haid': starts.map(_iso).toList(),
      'periodDuration': periodDuration,
      'durasi_haid': periodDuration,
      'hasLoggedPeriod': true,
    };
    data.value = updated;
    return updated;
  }
}

class MenstrualCycleRecord {
  final DateTime lastPeriodDate;
  final int periodDuration;
  final int cycleLength;
  final List<DateTime> extraPeriodDates;
  final bool hasLoggedPeriod;

  const MenstrualCycleRecord({
    required this.lastPeriodDate,
    required this.periodDuration,
    required this.cycleLength,
    this.extraPeriodDates = const [],
    this.hasLoggedPeriod = true,
  });

  static DateTime normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Semua tanggal hari pertama haid di data, urut dari yang terlama.
  static List<DateTime> periodStartsOf(Map<String, dynamic>? data) {
    final list = data?['lastPeriodDates'];
    final last = data?['lastPeriodDate'];
    return <DateTime>{
      if (list is List) ...list.whereType<DateTime>().map(normalizeDate),
      if (last is DateTime) normalizeDate(last),
    }.toList()
      ..sort();
  }

  MenstrualCycleRecord copyWith({
    DateTime? lastPeriodDate,
    int? periodDuration,
    int? cycleLength,
    List<DateTime>? extraPeriodDates,
    bool? hasLoggedPeriod,
  }) {
    return MenstrualCycleRecord(
      lastPeriodDate: lastPeriodDate != null
          ? normalizeDate(lastPeriodDate)
          : this.lastPeriodDate,
      periodDuration: periodDuration ?? this.periodDuration,
      cycleLength: cycleLength ?? this.cycleLength,
      extraPeriodDates: extraPeriodDates ?? this.extraPeriodDates,
      hasLoggedPeriod: hasLoggedPeriod ?? this.hasLoggedPeriod,
    );
  }

  Map<String, dynamic> toJson() {
    final y = lastPeriodDate.year.toString().padLeft(4, '0');
    final m = lastPeriodDate.month.toString().padLeft(2, '0');
    final d = lastPeriodDate.day.toString().padLeft(2, '0');
    return {
      'tanggal_haid_terakhir': '$y-$m-$d',
      'durasi_haid': periodDuration,
      'panjang_siklus': cycleLength,
      'pola_siklus': (cycleLength < 21 || cycleLength > 35)
          ? 'Tidak Teratur'
          : 'Teratur',
      'has_logged_period': hasLoggedPeriod,
    };
  }

  Map<String, dynamic> toQuestionnaireMap(Map<String, dynamic>? existing) {
    return {
      ...?existing,
      'lastPeriodDate': lastPeriodDate,
      'periodDuration': periodDuration,
      'cycleLength': cycleLength,
      'hasLoggedPeriod': hasLoggedPeriod,
      ...toJson(),
    };
  }

  /// Bulan pencatatan awal (awal bulan dari lastPeriodDate).
  /// Bulan sebelumnya tidak menampilkan fase haid/subur.
  DateTime get _recordingMonthStart =>
      DateTime(lastPeriodDate.year, lastPeriodDate.month, 1);

  bool _isBeforeRecordingMonth(DateTime date) {
    if (!hasLoggedPeriod) return true;
    final targetMonthStart = DateTime(date.year, date.month, 1);
    return targetMonthStart.isBefore(_recordingMonthStart);
  }

  /// Mengembalikan offset siklus (0 = siklus yang dicatat, >0 = prediksi ke depan, <0 = ke belakang).
  int? _cycleOffsetFor(DateTime date) {
    if (_isBeforeRecordingMonth(date)) return null;
    final target = normalizeDate(date);
    final diffDays = target.difference(lastPeriodDate).inDays;
    if (diffDays < 0) return null;
    return diffDays ~/ cycleLength;
  }

  bool isExtraPeriodDate(DateTime date) {
    final target = normalizeDate(date);
    return extraPeriodDates.any((d) => normalizeDate(d) == target);
  }

  /// Tanggal haid aktual (siklus yang sudah tercatat atau extraPeriodDates).
  bool isActualPeriodDate(DateTime date) {
    if (!hasLoggedPeriod) return false;
    final target = normalizeDate(date);
    // Riwayat haid bulan-bulan sebelumnya tetap ditampilkan
    if (isExtraPeriodDate(target)) return true;
    if (_isBeforeRecordingMonth(date)) return false;

    final endExclusive = lastPeriodDate.add(Duration(days: periodDuration));
    return !target.isBefore(lastPeriodDate) && target.isBefore(endExclusive);
  }

  /// Tanggal haid prediksi (siklus berikutnya setelah siklus terakhir dicatat).
  bool isPredictedPeriodDate(DateTime date) {
    if (_isBeforeRecordingMonth(date)) return false;
    final target = normalizeDate(date);
    if (isActualPeriodDate(target)) return false;

    for (int offset = 1; offset <= 12; offset++) {
      final start = lastPeriodDate.add(Duration(days: offset * cycleLength));
      final endExclusive = start.add(Duration(days: periodDuration));
      if (!target.isBefore(start) && target.isBefore(endExclusive)) {
        return true;
      }
    }
    return false;
  }

  /// Prediksi yang sudah lewat harinya & user belum catat haid baru -> abu-abu.
  bool isOverduePredictedPeriodDate(DateTime date, DateTime today) {
    final normalizedToday = normalizeDate(today);
    final target = normalizeDate(date);
    return isPredictedPeriodDate(target) && target.isBefore(normalizedToday);
  }

  bool isPeriodDate(DateTime date) =>
      isActualPeriodDate(date) || isPredictedPeriodDate(date);

  bool isFertileDate(DateTime date) {
    if (_isBeforeRecordingMonth(date)) return false;
    final target = normalizeDate(date);
    if (isPeriodDate(target)) return false;

    // Ovulasi diperkirakan 14 hari sebelum haid berikutnya
    final ovulationOffset = (cycleLength - 14).clamp(10, cycleLength - 2) - 1;
    for (int cycleOffset = 0; cycleOffset <= 12; cycleOffset++) {
      final cycleStart = lastPeriodDate.add(
        Duration(days: cycleOffset * cycleLength),
      );
      final ovulationDate = cycleStart.add(Duration(days: ovulationOffset));
      final fertileStart = ovulationDate.subtract(const Duration(days: 4));
      final fertileEnd = ovulationDate.add(const Duration(days: 1));

      if (!target.isBefore(fertileStart) && !target.isAfter(fertileEnd)) {
        return true;
      }
    }
    return false;
  }

  /// Hari ke-berapa dari siklus haid aktif (1..cycleLength), null jika di luar rentang.
  int? cycleDayOf(DateTime date) {
    if (!hasLoggedPeriod) return null;
    final target = normalizeDate(date);
    final diff = target.difference(lastPeriodDate).inDays;
    if (diff < 0) return null;
    return (diff % cycleLength) + 1;
  }

  /// Jumlah hari keterlambatan dari jadwal haid prediksi terdekat yang sudah lewat.
  int overdueDays(DateTime today) {
    if (!hasLoggedPeriod) return 0;
    final normalizedToday = normalizeDate(today);
    int maxOverdue = 0;

    for (int offset = 1; offset <= 6; offset++) {
      final predictedStart = lastPeriodDate.add(
        Duration(days: offset * cycleLength),
      );
      if (!predictedStart.isBefore(normalizedToday)) break;
      final diff = normalizedToday.difference(predictedStart).inDays;
      if (diff > maxOverdue) maxOverdue = diff;
    }
    return maxOverdue;
  }

  factory MenstrualCycleRecord.fromQuestionnaire(
    Map<String, dynamic>? data,
  ) {
    final now = DateTime.now();
    final today = normalizeDate(now);

    final starts = periodStartsOf(data);
    final hasLogged =
        data?['hasLoggedPeriod'] as bool? ?? starts.isNotEmpty;
    final lastPeriod = starts.isNotEmpty ? starts.last : today;

    final rawCycle = data?['cycleLength'];
    int cycleLength = 28;
    if (rawCycle is int && rawCycle > 0) {
      cycleLength = rawCycle;
    } else if (rawCycle != null) {
      final text = rawCycle.toString();
      if (text.contains('21')) cycleLength = 21;
      if (text.contains('35')) cycleLength = 35;
    } else if (starts.length >= 2) {
      // Belum ditanyakan: hitung dari jarak dua haid terakhir
      final gap = lastPeriod.difference(starts[starts.length - 2]).inDays;
      if (gap >= 21 && gap <= 45) cycleLength = gap;
    }

    final rawPeriod = data?['periodDuration'];
    int periodDuration = 5;
    if (rawPeriod is int && rawPeriod > 0) {
      periodDuration = rawPeriod;
    } else if (rawPeriod != null) {
      final text = rawPeriod.toString();
      if (text.contains('1-2')) periodDuration = 2;
      if (text.contains('3-5')) periodDuration = 4;
      if (text.contains('6-7') || text.contains('7')) periodDuration = 7;
    }

    // Haid sebelumnya ikut ditandai di kalender sepanjang durasinya
    final history = <DateTime>[
      for (final start in starts)
        if (start != lastPeriod)
          for (var i = 0; i < periodDuration; i++)
            DateTime(start.year, start.month, start.day + i),
    ];

    return MenstrualCycleRecord(
      lastPeriodDate: lastPeriod,
      periodDuration: periodDuration,
      cycleLength: cycleLength,
      extraPeriodDates: history,
      hasLoggedPeriod: hasLogged,
    );
  }
}