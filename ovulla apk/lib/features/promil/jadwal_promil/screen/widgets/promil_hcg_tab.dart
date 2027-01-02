import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_form_card.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_guide_card.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_log_widgets.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/hcg/promil_hcg_palette.dart';
import 'package:ovulla/features/promil/jadwal_promil/service/strip_test_analyzer.dart';

class PromilHcgTab extends StatefulWidget {
  final PromilScheduleData schedule;

  const PromilHcgTab({super.key, required this.schedule});

  @override
  State<PromilHcgTab> createState() => _PromilHcgTabState();
}

class _PromilHcgTabState extends State<PromilHcgTab> {
  static const List<HcgGuideStepItem> _defaultGuideSteps = [
    HcgGuideStepItem(
      icon: Icons.event_available_rounded,
      text: 'Tes saat telat haid',
    ),
    HcgGuideStepItem(icon: Icons.wb_sunny_outlined, text: 'Urine pagi pertama'),
    HcgGuideStepItem(icon: Icons.timer_outlined, text: 'Baca 3–5 menit'),
    HcgGuideStepItem(icon: Icons.repeat_rounded, text: 'Ulang 48 jam'),
    HcgGuideStepItem(icon: Icons.medical_services_outlined, text: 'Cek dokter'),
  ];

  int _cycleIndex = 0;

  bool _expandGuide = false;
  bool _isAddingHcg = false;
  String? _hcgScanPath;
  TestResultStatus? _detectedResult;
  bool _isAnalyzing = false;
  TimeOfDay _hcgTime = TimeOfDay.now();
  final List<HcgTestLog> _hcgLogs = [];

  @override
  void initState() {
    super.initState();
    _hcgTime = TimeOfDay.now();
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
    for (final log in _hcgLogs) {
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
    return !today.isBefore(_activeCycleStart) &&
        !today.isAfter(_activeCycleEnd);
  }

  List<HcgTestLog> get _filteredLogs {
    final start = _activeCycleStart;
    final endExclusive = _activeCycleEnd.add(const Duration(days: 1));
    return _hcgLogs.where((log) {
      final d = _dateOnly(log.dateTime);
      return !d.isBefore(start) && d.isBefore(endExclusive);
    }).toList();
  }

  List<HcgGuideStepItem> get _guideSteps {
    final points = widget.schedule.hcgGuidePoints;
    if (points.isEmpty) return _defaultGuideSteps;

    return List.generate(points.length, (i) {
      final fallback = _defaultGuideSteps[i % _defaultGuideSteps.length];
      return HcgGuideStepItem(icon: fallback.icon, text: points[i].trim());
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _hcgTime,
    );
    if (picked != null && mounted) {
      setState(() => _hcgTime = picked);
    }
  }

  Future<void> _openScanner() async {
    setState(() {
      _isAddingHcg = true;
      _hcgTime = TimeOfDay.now();
    });

    final capturedPath = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const HcgStripCameraPage()),
    );

    if (!mounted) return;
    if (capturedPath != null && capturedPath.isNotEmpty) {
      setState(() {
        _hcgScanPath = capturedPath;
        _isAnalyzing = true;
        _detectedResult = null;
        _hcgTime = TimeOfDay.now();
      });

      final result = await StripTestAnalyzer.analyzeHcgStrip(capturedPath);

      if (!mounted) return;
      setState(() {
        _detectedResult = result;
        _isAnalyzing = false;
      });
    } else if (_hcgLogs.isNotEmpty && _hcgScanPath == null) {
      setState(() => _isAddingHcg = false);
    }
  }

  void _saveHcgTest() {
    final status = _detectedResult ?? TestResultStatus.negatif;
    final now = DateTime.now();
    final targetDay = _isCurrentCycle ? _dateOnly(now) : _activeCycleStart;
    final entryDateTime = DateTime(
      targetDay.year,
      targetDay.month,
      targetDay.day,
      _hcgTime.hour,
      _hcgTime.minute,
    );

    final entry = HcgTestLog(
      id: now.microsecondsSinceEpoch.toString(),
      imagePath: _hcgScanPath,
      dateTime: entryDateTime,
      timeLabel: PromilHcgPalette.formatClock(_hcgTime),
      result: status,
    );

    setState(() {
      _hcgLogs.insert(0, entry);
      _hcgScanPath = null;
      _detectedResult = null;
      _isAnalyzing = false;
      _hcgTime = TimeOfDay.now();
      _isAddingHcg = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: RichText(
          text: TextSpan(
            style: PromilHcgPalette.font(
              13,
              FontWeight.w600,
              color: Colors.white,
            ),
            children: [
              const TextSpan(text: 'Hasil tes hCG ('),
              TextSpan(
                text: status.label,
                style: PromilHcgPalette.font(
                  13,
                  FontWeight.w800,
                  color: status == TestResultStatus.positif
                      ? const Color(0xFF4ADE80)
                      : PromilHcgPalette.peakPink,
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
    final showInputForm = _hcgScanPath != null || (!hasLogs && _isAddingHcg);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 32),
      children: [
        // Card siklus dengan buku panduan di sampingnya
        Row(
          children: [
            Expanded(
              child: PromilHcgCycleStepper(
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
            PromilHcgGuideCard(
              expanded: _expandGuide,
              onToggle: () => setState(() => _expandGuide = !_expandGuide),
              steps: _guideSteps,
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (!hasLogs && !showInputForm)
          PromilHcgEmptyCard(onOpenScanner: _openScanner),
        if (showInputForm)
          PromilHcgFormCard(
            scanPath: _hcgScanPath,
            detectedResult: _detectedResult,
            isAnalyzing: _isAnalyzing,
            time: _hcgTime,
            onRescan: _openScanner,
            onPickTime: _pickTime,
            onSave: _saveHcgTest,
          ),
        if (hasLogs) ...[
          for (final log in filteredLogs) ...[
            PromilHcgLogCard(log: log),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _openScanner,
              icon: const Icon(
                Icons.add_rounded,
                color: PromilHcgPalette.peakPink,
              ),
              label: Text(
                'Tambah hasil tes',
                style: PromilHcgPalette.font(13.5, FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(
                  color: PromilHcgPalette.cardBorder,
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