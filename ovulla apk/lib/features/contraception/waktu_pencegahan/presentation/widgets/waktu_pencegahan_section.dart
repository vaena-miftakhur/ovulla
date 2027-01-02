import 'package:flutter/material.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/model/waktu_pencegahan_models.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/presentation/pages/waktu_pencegahan_detail_page.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/presentation/widgets/waktu_pencegahan_card.dart';

class WaktuPencegahanSection extends StatefulWidget {
  final DateTime cycleStartDate;
  final int cycleLength;
  final int periodLength;
  final ContraceptionSettings? initialSettings;
  final ValueChanged<ContraceptionSettings>? onSettingsChanged;
  final VoidCallback? onMarkDone;
  final int initialTabIndex;

  const WaktuPencegahanSection({
    super.key,
    required this.cycleStartDate,
    this.cycleLength = 28,
    this.periodLength = 5,
    this.initialSettings,
    this.onSettingsChanged,
    this.onMarkDone,
    this.initialTabIndex = 0,
  });

  /// Konstruktor praktis jika beranda menerima `cycleDay` dari data siklus user.
  factory WaktuPencegahanSection.fromCycleDay({
    Key? key,
    required int cycleDay,
    required int cycleLength,
    required int periodLength,
    ContraceptionSettings? initialSettings,
    ValueChanged<ContraceptionSettings>? onSettingsChanged,
    VoidCallback? onMarkDone,
    int initialTabIndex = 0,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final safeDay = cycleDay.clamp(1, cycleLength);
    final derivedStart = today.subtract(Duration(days: safeDay - 1));

    return WaktuPencegahanSection(
      key: key,
      cycleStartDate: derivedStart,
      cycleLength: cycleLength,
      periodLength: periodLength,
      initialSettings: initialSettings,
      onSettingsChanged: onSettingsChanged,
      onMarkDone: onMarkDone,
      initialTabIndex: initialTabIndex,
    );
  }

  @override
  State<WaktuPencegahanSection> createState() => _WaktuPencegahanSectionState();
}

class _WaktuPencegahanSectionState extends State<WaktuPencegahanSection> {
  late ContraceptionSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings =
        widget.initialSettings ??
        ContraceptionSettings.initial(widget.cycleStartDate);
  }

  @override
  void didUpdateWidget(covariant WaktuPencegahanSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSettings != null &&
        widget.initialSettings != oldWidget.initialSettings) {
      _settings = widget.initialSettings!;
    }
  }

  void _handleMarkDone() {
    final now = DateTime.now();
    final newEntry = ContraceptionHistoryItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: '${_settings.method.label} · ${_settings.formattedTime}',
      dateTime: now,
      status: HistoryStatus.selesai,
    );

    final updated = ContraceptionSettings(
      isConfigured: _settings.isConfigured,
      method: _settings.method,
      lastUsedOrIntercourseDate: now,
      hour: _settings.hour,
      minute: _settings.minute,
      history: [newEntry, ..._settings.history],
    );

    setState(() => _settings = updated);
    widget.onSettingsChanged?.call(updated);
    widget.onMarkDone?.call();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('${_settings.method.label} ditandai sudah selesai.'),
      ),
    );
  }

  void _openDetail(BuildContext context, WaktuPencegahanSchedule schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WaktuPencegahanDetailPage(
          schedule: schedule,
          initialSettings: _settings,
          initialTabIndex: widget.initialTabIndex,
          onSettingsChanged: (updated) {
            setState(() => _settings = updated);
            widget.onSettingsChanged?.call(updated);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = WaktuPencegahanCalculator.calculate(
      cycleStartDate: widget.cycleStartDate,
      cycleLength: widget.cycleLength,
      periodLength: widget.periodLength,
    );

    return WaktuPencegahanCard(
      schedule: schedule,
      contraceptionSettings: _settings,
      onMarkDone: _handleMarkDone,
      onTap: () => _openDetail(context, schedule),
    );
  }
}
