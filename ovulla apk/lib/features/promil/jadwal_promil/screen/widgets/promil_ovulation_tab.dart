import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_form_card.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_guide_card.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_log_widgets.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_palette.dart';

class PromilOvulationTab extends StatefulWidget {
  final PromilScheduleData schedule;

  const PromilOvulationTab({super.key, required this.schedule});

  @override
  State<PromilOvulationTab> createState() => _PromilOvulationTabState();
}

class _PromilOvulationTabState extends State<PromilOvulationTab> {
  static const List<OvulationGuideStepItem> _defaultGuideSteps = [
    OvulationGuideStepItem(
      icon: Icons.schedule_rounded,
      text: 'Tes jam 10.00–20.00',
    ),
    OvulationGuideStepItem(
      icon: Icons.no_drinks_rounded,
      text: 'Puasa minum 1–2 jam',
    ),
    OvulationGuideStepItem(icon: Icons.timer_rounded, text: 'Baca 5–15 menit'),
    OvulationGuideStepItem(
      icon: Icons.compare_arrows_rounded,
      text: 'Garis T ≥ C puncak',
    ),
  ];

  int _cycleIndex = 0;
  bool _expandGuide = false;
  final List<OvulationTestLog> _ovulationLogs = [];

  @override
  void initState() {
    super.initState();
    _cycleIndex = _currentCycleIndex;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  int get _cycleLengthDays => widget.schedule.cycleLength.clamp(16, 45);

  DateTime get _firstRecordedPeriodStart =>
      _dateOnly(widget.schedule.cycleStartDate);

  int? _cycleIndexForDate(DateTime date) {
    final d = _dateOnly(date);
    final diffDays = d.difference(_firstRecordedPeriodStart).inDays;
    if (diffDays < 0) return null;
    return diffDays ~/ _cycleLengthDays;
  }

  int get _currentCycleIndex {
    final idx = _cycleIndexForDate(DateTime.now());
    return idx == null ? 0 : idx;
  }

  int get _maxCycleIndex {
    int maxIdx = _currentCycleIndex;
    for (final log in _ovulationLogs) {
      final idx = _cycleIndexForDate(log.dateTime);
      if (idx != null && idx > maxIdx) {
        maxIdx = idx;
      }
    }
    return maxIdx;
  }

  bool get _canGoPrevious => _cycleIndex > 0;
  bool get _canGoNext => _cycleIndex < _maxCycleIndex;

  DateTime get _activeCycleStart => _firstRecordedPeriodStart.add(
    Duration(days: _cycleIndex * _cycleLengthDays),
  );

  DateTime get _activeCycleEnd =>
      _activeCycleStart.add(Duration(days: _cycleLengthDays - 1));

  bool get _isCurrentCycle {
    final today = _dateOnly(DateTime.now());
    return !today.isBefore(_activeCycleStart) && !today.isAfter(_activeCycleEnd);
  }

  Color _levelColor(OvulationLineLevel level) {
    return switch (level) {
      OvulationLineLevel.puncak ||
      OvulationLineLevel.rendah => PromilOvulationPalette.peakPink,
      OvulationLineLevel.tinggi => PromilOvulationPalette.navy,
    };
  }

  List<OvulationTestLog> get _filteredLogs {
    final start = _activeCycleStart;
    final endExclusive = _activeCycleEnd.add(const Duration(days: 1));
    return _ovulationLogs.where((log) {
      final d = _dateOnly(log.dateTime);
      return !d.isBefore(start) && d.isBefore(endExclusive);
    }).toList();
  }

  // Ikon dipilih dari isi teks, jadi tetap cocok walau urutannya berubah.
  IconData _iconFor(String text) {
    final t = text.toLowerCase();
    if (t.contains('mulai tes')) return Icons.event_available_rounded;
    if (t.contains('puasa')) return Icons.no_drinks_rounded;
    if (t.contains('baca')) return Icons.timer_rounded;
    if (t.contains('lanjut')) return Icons.event_repeat_rounded;
    if (t.contains('stop')) return Icons.front_hand_rounded;
    if (RegExp(r'\bhb\b').hasMatch(t)) return Icons.favorite_rounded;
    if (t.contains('jam')) return Icons.schedule_rounded;
    return Icons.compare_arrows_rounded;
  }

  List<OvulationGuideStepItem> get _guideSteps {
    final points = widget.schedule.ovulationGuidePoints;
    if (points.isEmpty) return _defaultGuideSteps;

    return [
      for (final point in points)
        OvulationGuideStepItem(icon: _iconFor(point), text: point.trim()),
    ];
  }

  Future<String?> _capture() async {
    final path = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const OvulationStripCameraPage()),
    );
    return (path != null && path.isNotEmpty) ? path : null;
  }

  Future<void> _addTest() async {
    var scanPath = await _capture();
    if (!mounted) return;
    // Batal foto saat sudah ada riwayat = batal menambah.
    if (scanPath == null && _ovulationLogs.isNotEmpty) return;

    var level = OvulationLineLevel.rendah;
    var date = DateTime.now();
    var time = TimeOfDay.now();

    while (true) {
      final action = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        enableDrag: false, // supaya geser roda tidak menutup popup
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => StatefulBuilder(
          builder: (sheetContext, setSheetState) => SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: PromilOvulationFormCard(
                scanPath: scanPath,
                selectedLevel: level,
                date: date,
                time: time,
                onDateChanged: (d) => date = d,
                onTimeChanged: (t) => time = t,
                onSelectLevel: (l) => setSheetState(() => level = l),
                onCancel: () => Navigator.pop(sheetContext),
                onRescan: () => Navigator.pop(sheetContext, 'rescan'),
                onSave: () => Navigator.pop(sheetContext, 'save'),
              ),
            ),
          ),
        ),
      );
      if (!mounted) return;

      if (action == 'rescan') {
        final newPath = await _capture();
        if (!mounted) return;
        scanPath = newPath ?? scanPath;
        continue;
      }
      if (action == 'save') _saveTest(scanPath, level, date, time);
      return;
    }
  }

  void _saveTest(
    String? scanPath,
    OvulationLineLevel level,
    DateTime date,
    TimeOfDay time,
  ) {
    final entryDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    final entry = OvulationTestLog(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: scanPath,
      dateTime: entryDateTime,
      timeLabel: PromilOvulationPalette.formatClock(time),
      level: level,
    );

    final targetIndex = _cycleIndexForDate(entryDateTime);

    setState(() {
      _ovulationLogs.insert(0, entry);
      if (targetIndex != null) {
        // Pindah ke siklus hasil tes supaya langsung terlihat.
        _cycleIndex = targetIndex.clamp(0, _maxCycleIndex);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: RichText(
          text: TextSpan(
            style: PromilOvulationPalette.font(
              13,
              FontWeight.w600,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: 'Hasil tes ovulasi ('),
              TextSpan(
                text: entry.level.label,
                style: PromilOvulationPalette.font(
                  13,
                  FontWeight.w800,
                  color: PromilOvulationPalette.peakPink,
                ),
              ),
              const TextSpan(text: ') disimpan.'),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredLogs = _filteredLogs;
    final hasLogs = filteredLogs.isNotEmpty;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
      children: [
        // Card siklus dengan buku panduan di sampingnya
        Row(
          children: [
            Expanded(
              child: PromilCycleStepper(
                cycleStart: _activeCycleStart,
                cycleEnd: _activeCycleEnd,
                isCurrentCycle: _isCurrentCycle,
                canGoPrevious: _canGoPrevious,
                canGoNext: _canGoNext,
                onPrevious: () {
                  if (_canGoPrevious) setState(() => _cycleIndex--);
                },
                onNext: () {
                  if (_canGoNext) setState(() => _cycleIndex++);
                },
              ),
            ),
            const SizedBox(width: 10),
            PromilOvulationGuideCard(
              expanded: _expandGuide,
              onToggle: () => setState(() => _expandGuide = !_expandGuide),
              steps: _guideSteps,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!hasLogs) PromilOvulationEmptyCard(onOpenScanner: _addTest),
        if (hasLogs) ...[
          for (final log in filteredLogs) ...[
            PromilOvulationLogCard(
              log: log,
              levelColor: _levelColor(log.level),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _addTest,
              icon: const Icon(
                Icons.add_rounded,
                color: PromilOvulationPalette.peakPink,
              ),
              label: Text(
                'Tambah hasil tes',
                style: PromilOvulationPalette.font(13.5, FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(
                  color: PromilOvulationPalette.cardBorder,
                  width: 1.3,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}