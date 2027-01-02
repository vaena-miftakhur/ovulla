enum ContraceptionCategory {
  hormonal('Kontrasepsi Hormonal'),
  penghalangFisik('Kontrasepsi Penghalang Fisik');

  const ContraceptionCategory(this.label);
  final String label;
}

enum ContraceptionMethod {
  pilKB(
    'Pil KB',
    'Minum rutin setiap hari di jam yang sama',
    ContraceptionCategory.hormonal,
  ),
  pilProgestin(
    'Pil KB Progestin',
    'Mengandung progestin, cocok bila tidak cocok estrogen',
    ContraceptionCategory.hormonal,
  ),
  kbSuntik(
    'KB Suntik',
    'Jadwal suntik berkala sesuai anjuran',
    ContraceptionCategory.hormonal,
  ),
  iudHormonal(
    'IUD Hormonal',
    'Perlindungan jangka panjang berbentuk T',
    ContraceptionCategory.hormonal,
  ),
  kondom(
    'Kondom',
    'Digunakan setiap kali berhubungan',
    ContraceptionCategory.penghalangFisik,
  ),
  spermisida(
    'Spermisida',
    'Jeli, krim, atau busa sebelum penetrasi',
    ContraceptionCategory.penghalangFisik,
  ),
  diafragmaCervicalCap(
    'Diafragma & Cervical Cap',
    'Penutup leher rahim bersama spermisida',
    ContraceptionCategory.penghalangFisik,
  ),
  iudNonhormonal(
    'IUD Nonhormonal',
    'Perlindungan tembaga jangka panjang',
    ContraceptionCategory.penghalangFisik,
  );

  const ContraceptionMethod(this.label, this.description, this.category);
  final String label;
  final String description;
  final ContraceptionCategory category;

  static List<ContraceptionMethod> byCategory(ContraceptionCategory target) =>
      values.where((m) => m.category == target).toList();
}

enum HistoryStatus {
  selesai('Selesai'),
  terlewat('Terlewat');

  const HistoryStatus(this.label);
  final String label;
}

class ContraceptionHistoryItem {
  final String id;
  final String title;
  final DateTime dateTime;
  final HistoryStatus status;

  const ContraceptionHistoryItem({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.status,
  });

  ContraceptionHistoryItem copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    HistoryStatus? status,
  }) {
    return ContraceptionHistoryItem(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
    );
  }
}

class ContraceptionSettings {
  final bool isConfigured;
  final ContraceptionMethod method;
  final DateTime lastUsedOrIntercourseDate;
  final int hour;
  final int minute;
  final List<ContraceptionHistoryItem> history;

  const ContraceptionSettings({
    required this.isConfigured,
    required this.method,
    required this.lastUsedOrIntercourseDate,
    required this.hour,
    required this.minute,
    required this.history,
  });

  factory ContraceptionSettings.initial(DateTime anchorDate) {
    return ContraceptionSettings(
      isConfigured: false,
      method: ContraceptionMethod.pilKB,
      lastUsedOrIntercourseDate: anchorDate,
      hour: 20,
      minute: 0,
      history: const [],
    );
  }

  String get formattedTime {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  String get scheduleSummary {
    if (!isConfigured) return '';
    switch (method) {
      case ContraceptionMethod.pilKB:
      case ContraceptionMethod.pilProgestin:
        return 'Jadwal minum pil: Setiap hari pukul $formattedTime';
      case ContraceptionMethod.kbSuntik:
        final nextInjection =
            lastUsedOrIntercourseDate.add(const Duration(days: 84));
        return 'Jadwal suntik berikutnya: ${_formatShortDate(nextInjection)} · $formattedTime';
      case ContraceptionMethod.iudHormonal:
      case ContraceptionMethod.iudNonhormonal:
        return 'Kontrasepsi aktif (${method.label}) · Pengingat cek: $formattedTime';
      case ContraceptionMethod.kondom:
      case ContraceptionMethod.spermisida:
      case ContraceptionMethod.diafragmaCervicalCap:
        return 'Pengingat ${method.label.toLowerCase()} & evaluasi: $formattedTime';
    }
  }

  static String _formatShortDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

class IntercoursePhaseGuide {
  final String dateRangeLabel;
  final String tag;
  final String actionText;
  final String explanation;
  final bool isHighRisk;

  const IntercoursePhaseGuide({
    required this.dateRangeLabel,
    required this.tag,
    required this.actionText,
    required this.explanation,
    required this.isHighRisk,
  });
}

class WaktuPencegahanSchedule {
  final String highRiskRangeText;
  final List<DateTime> highRiskDates;
  final int cycleLength;
  final List<IntercoursePhaseGuide> phases;

  const WaktuPencegahanSchedule({
    required this.highRiskRangeText,
    required this.highRiskDates,
    required this.cycleLength,
    required this.phases,
  });
}

class _RawCyclePhase {
  final DateTime start;
  final DateTime end;
  final String tag;
  final String actionText;
  final String explanation;
  final bool isHighRisk;

  const _RawCyclePhase({
    required this.start,
    required this.end,
    required this.tag,
    required this.actionText,
    required this.explanation,
    required this.isHighRisk,
  });
}

class WaktuPencegahanCalculator {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static String fmt(DateTime d) => '${d.day} ${_months[d.month - 1]}';

  static String fmtRange(DateTime start, DateTime end) {
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return fmt(start);
    }
    return '${fmt(start)} – ${fmt(end)}';
  }

  static List<_RawCyclePhase> _buildCycleTimeline({
    required DateTime cycleStart,
    required int cycleLength,
    required int periodLength,
  }) {
    final ovulationIndex = (cycleLength - 14).clamp(6, cycleLength - 4);

    final periodStart = cycleStart;
    final periodEnd = cycleStart.add(
      Duration(days: (periodLength - 1).clamp(0, cycleLength - 1)),
    );

    final prepStart = periodEnd.add(const Duration(days: 1));
    final fertileStartIdx = (ovulationIndex - 5).clamp(1, cycleLength - 1);
    final fertileEndIdx = (ovulationIndex + 1).clamp(fertileStartIdx, cycleLength);

    final fertileStart = cycleStart.add(Duration(days: fertileStartIdx - 1));
    final fertileEnd = cycleStart.add(Duration(days: fertileEndIdx - 1));
    final prepEnd = fertileStart.subtract(const Duration(days: 1));

    final postStart = fertileEnd.add(const Duration(days: 1));
    final cycleEnd = cycleStart.add(Duration(days: cycleLength - 1));

    final timeline = <_RawCyclePhase>[
      _RawCyclePhase(
        start: periodStart,
        end: periodEnd,
        tag: 'Menstruasi',
        actionText: 'Gunakan pengaman saat berhubungan',
        explanation:
            'Lapisan dinding rahim sedang meluruh; meski peluang hamil lebih kecil, ovulasi lebih awal pada siklus pendek tetap mungkin terjadi.',
        isHighRisk: false,
      ),
    ];

    if (!prepEnd.isBefore(prepStart)) {
      timeline.add(
        _RawCyclePhase(
          start: prepStart,
          end: prepEnd,
          tag: 'Pra-subur',
          actionText: 'Siapkan pengaman sebelum berhubungan',
          explanation:
              'Sel telur belum dilepaskan, namun tubuh mulai bersiap menuju ovulasi dan sperma dapat bertahan hingga beberapa hari di saluran reproduksi.',
          isHighRisk: false,
        ),
      );
    }

    timeline.add(
      _RawCyclePhase(
        start: fertileStart,
        end: fertileEnd,
        tag: 'Peluang tinggi',
        actionText: 'Tunda berhubungan atau gunakan pengaman',
        explanation:
            'Sel telur berada pada masa pelepasan/ovulasi sehingga paling siap dibuahi; hindari berhubungan tanpa proteksi pada periode ini.',
        isHighRisk: true,
      ),
    );

    if (!cycleEnd.isBefore(postStart)) {
      timeline.add(
        _RawCyclePhase(
          start: postStart,
          end: cycleEnd,
          tag: 'Fase luteal',
          actionText: 'Tetap gunakan pengaman saat berhubungan',
          explanation:
              'Masa ovulasi berlalu, namun perkiraan siklus tetap bersifat estimasi sehingga proteksi konsisten tetap diperlukan.',
          isHighRisk: false,
        ),
      );
    }

    return timeline;
  }

  static WaktuPencegahanSchedule calculate({
    required DateTime cycleStartDate,
    int cycleLength = 28,
    int periodLength = 5,
    DateTime? referenceDate,
  }) {
    final anchor = DateTime(
      cycleStartDate.year,
      cycleStartDate.month,
      cycleStartDate.day,
    );
    final refRaw = referenceDate ?? DateTime.now();
    final today = DateTime(refRaw.year, refRaw.month, refRaw.day);

    final elapsedDays = today.difference(anchor).inDays;
    final cycleOffset = elapsedDays >= 0 ? elapsedDays ~/ cycleLength : 0;
    final currentCycleStart =
        anchor.add(Duration(days: cycleOffset * cycleLength));
    final nextCycleStart = currentCycleStart.add(Duration(days: cycleLength));

    final currentTimeline = _buildCycleTimeline(
      cycleStart: currentCycleStart,
      cycleLength: cycleLength,
      periodLength: periodLength,
    );
    final nextTimeline = _buildCycleTimeline(
      cycleStart: nextCycleStart,
      cycleLength: cycleLength,
      periodLength: periodLength,
    );

    final combinedTimeline = [...currentTimeline, ...nextTimeline];
    final upcomingRaw = combinedTimeline
        .where((phase) => phase.start.isAfter(today))
        .take(currentTimeline.length)
        .toList();

    final List<IntercoursePhaseGuide> phases = [
      for (final item in upcomingRaw)
        IntercoursePhaseGuide(
          dateRangeLabel: item.isHighRisk
              ? '${fmtRange(item.start, item.end)} (masa subur)'
              : fmtRange(item.start, item.end),
          tag: item.tag,
          actionText: item.actionText,
          explanation: item.explanation,
          isHighRisk: item.isHighRisk,
        ),
    ];

    final fertilePhase = combinedTimeline.firstWhere(
      (phase) => phase.isHighRisk && !phase.end.isBefore(today),
      orElse: () => currentTimeline.firstWhere((phase) => phase.isHighRisk),
    );

    final int fertileSpanDays =
        fertilePhase.end.difference(fertilePhase.start).inDays;
    final List<DateTime> highRiskDates = [
      for (int i = 0; i <= fertileSpanDays; i++)
        fertilePhase.start.add(Duration(days: i)),
    ];

    return WaktuPencegahanSchedule(
      highRiskRangeText: fmtRange(fertilePhase.start, fertilePhase.end),
      highRiskDates: highRiskDates,
      cycleLength: cycleLength,
      phases: phases,
    );
  }
}