import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

enum TestResultStatus {
  positif('Positif'),
  negatif('Negatif');

  const TestResultStatus(this.label);
  final String label;
}

enum OvulationLineLevel {
  rendah('Rendah'),
  tinggi('Tinggi'),
  puncak('Puncak');

  const OvulationLineLevel(this.label);
  final String label;
}

class OvulationTestLog {
  final String id;
  final String? imagePath;
  final DateTime dateTime;
  final String timeLabel;
  final OvulationLineLevel level;
  final String note;

  const OvulationTestLog({
    required this.id,
    this.imagePath,
    required this.dateTime,
    required this.timeLabel,
    required this.level,
    this.note = '',
  });
}

class HcgTestLog {
  final String id;
  final String? imagePath;
  final DateTime dateTime;
  final String timeLabel;
  final TestResultStatus result;

  const HcgTestLog({
    required this.id,
    this.imagePath,
    required this.dateTime,
    required this.timeLabel,
    required this.result,
  });
}

class PromilScheduleData {
  final DateTime cycleStartDate;
  final int cycleLength;
  final int periodDuration;
  final List<DateTime> recommendedIntercourseDates;
  final DateTime fertileStart;
  final DateTime fertileEnd;
  final DateTime peakFertileStart;
  final DateTime peakFertileEnd;
  final String peakFertileRangeText;
  final DateTime ovulationTestStartDate;
  final List<DateTime> ovulationTestDates;
  final List<String> ovulationGuidePoints;
  final DateTime hcgTestRecommendedDate;
  final List<String> hcgGuidePoints;
  final String cardSuggestionText;
  final List<String> intercourseFrequencyTips;
  final List<String> bestTimeTips;
  final List<String> generalPromilTips;

  const PromilScheduleData({
    required this.cycleStartDate,
    this.cycleLength = 28,
    this.periodDuration = 5,
    required this.recommendedIntercourseDates,
    required this.fertileStart,
    required this.fertileEnd,
    required this.peakFertileStart,
    required this.peakFertileEnd,
    required this.peakFertileRangeText,
    required this.ovulationTestStartDate,
    required this.ovulationTestDates,
    required this.ovulationGuidePoints,
    required this.hcgTestRecommendedDate,
    required this.hcgGuidePoints,
    required this.cardSuggestionText,
    required this.intercourseFrequencyTips,
    required this.bestTimeTips,
    required this.generalPromilTips,
  });
}

class JadwalPromilCalculator {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agt',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String fmtShort(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  static String fmtRange(DateTime start, DateTime end) {
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(end.year, end.month, end.day);
    if (s == e) return fmtShort(s);
    return '${fmtShort(s)} –${fmtShort(e)}';
  }

  static PromilScheduleData calculate({
    required DateTime cycleStartDate,
    int cycleLength = 28,
    int periodLength = 5,
  }) {
    // Catatan haid di kalender selalu didahulukan, supaya tanggal panduan
    // sama dengan yang ditandai di kalender
    final data = CycleDataStore.data.value;
    final logged = data == null
        ? null
        : MenstrualCycleRecord.fromQuestionnaire(data);
    final useLogged = logged != null && logged.hasLoggedPeriod;

    final start = MenstrualCycleRecord.normalizeDate(
      useLogged ? logged.lastPeriodDate : cycleStartDate,
    );
    final safeCycle = (useLogged ? logged.cycleLength : cycleLength).clamp(
      16,
      45,
    );
    final safePeriod = (useLogged ? logged.periodDuration : periodLength).clamp(
      1,
      (safeCycle - 7).clamp(1, 14),
    );

    // Hari ovulasi dalam siklus, dihitung dari 0 (aturan yang sama dengan kalender)
    final ovulationOffset = (safeCycle - 14).clamp(10, safeCycle - 2) - 1;

    // Siklus yang masa suburnya sedang berjalan atau berikutnya
    final today = MenstrualCycleRecord.normalizeDate(DateTime.now());
    final passed = today.difference(start).inDays - (ovulationOffset + 1);
    final cycle = passed <= 0 ? 0 : (passed + safeCycle - 1) ~/ safeCycle;

    DateTime dayAt(int offset) => DateTime(
      start.year,
      start.month,
      start.day + cycle * safeCycle + offset,
    );

    // Masa subur: 4 hari sebelum sampai 1 hari sesudah ovulasi, di luar haid
    final recommendedDates = <DateTime>[
      for (var i = ovulationOffset - 4; i <= ovulationOffset + 1; i++)
        if (i >= safePeriod) dayAt(i),
    ];
    if (recommendedDates.isEmpty) {
      recommendedDates.add(dayAt(ovulationOffset));
    }
    final fertileStart = recommendedDates.first;
    final fertileEnd = recommendedDates.last;

    // Puncak: sehari sebelum ovulasi dan hari ovulasi
    final peakStart = dayAt(ovulationOffset - 1);
    final peakEnd = dayAt(ovulationOffset);

    // Tes LH mulai di hari pertama masa subur
    final lhStart = fertileStart;
    final lhDates = [
      for (var i = 0; i <= 3; i++)
        DateTime(lhStart.year, lhStart.month, lhStart.day + i),
    ];

    // Tes kehamilan di hari pertama prediksi haid berikutnya
    final hcgDate = dayAt(safeCycle);

    return PromilScheduleData(
      cycleStartDate: start,
      cycleLength: safeCycle,
      periodDuration: safePeriod,
      recommendedIntercourseDates: recommendedDates,
      fertileStart: fertileStart,
      fertileEnd: fertileEnd,
      peakFertileStart: peakStart,
      peakFertileEnd: peakEnd,
      peakFertileRangeText: fmtRange(peakStart, peakEnd),
      ovulationTestStartDate: lhStart,
      ovulationTestDates: lhDates,
      ovulationGuidePoints: [
        'Mulai tes ${fmtShort(lhStart)}',
        'Lakukan tes di jam 10–20',
        'Puasa 1–2 jam sebelum melakukan tes',
        'Baca hasil setelah 5–15 mnt',
        'Jika 2 garis maka lakukan HB',
        'Apabila setelah 2 garis lalu samar maka stop HB (DPO)',
      ],
      hcgTestRecommendedDate: hcgDate,
      hcgGuidePoints: [
        'Mulai tes ${fmtShort(hcgDate)}',
        'Gunakan urine pagi pertama',
        'Celup 5–10 dtk hingga batas MAX',
        'Baca hasil dalam 3–5 mnt',
        'Garis samar? Ulangi 2–3 hari lagi',
      ],
      cardSuggestionText:
          'LH ${fmtShort(lhStart)} · HB 1–2 hr · hCG ${fmtShort(hcgDate)}.',
      intercourseFrequencyTips: const [
        'Tiap 1–2 hari',
        'Puncak: lebih rutin',
        'Jeda ≤ 5 hari',
      ],
      bestTimeTips: const ['Pagi 06–09', 'Malam tidur', 'Konsisten'],
      generalPromilTips: const [
        'Cek lendir subur',
        'Folat & tidur',
        'Konsul dokter',
      ],
    );
  }
}