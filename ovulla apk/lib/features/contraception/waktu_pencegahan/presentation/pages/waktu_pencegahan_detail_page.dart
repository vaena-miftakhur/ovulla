import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/model/waktu_pencegahan_models.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/presentation/pages/berhubungan_tab.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/presentation/pages/kontrasepsi_tab.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/presentation/widgets/pencegahan_header.dart';

class WaktuPencegahanDetailPage extends StatefulWidget {
  final WaktuPencegahanSchedule schedule;
  final ContraceptionSettings initialSettings;
  final ValueChanged<ContraceptionSettings>? onSettingsChanged;
  final int initialTabIndex;

  const WaktuPencegahanDetailPage({
    super.key,
    required this.schedule,
    required this.initialSettings,
    this.onSettingsChanged,
    this.initialTabIndex = 0,
  });

  @override
  State<WaktuPencegahanDetailPage> createState() =>
      _WaktuPencegahanDetailPageState();
}

class _WaktuPencegahanDetailPageState extends State<WaktuPencegahanDetailPage> {
  static const Color _navy = Color(0xFF0B1E3B);

  late int _selectedTab;
  late ContraceptionMethod _selectedMethod;
  late DateTime _lastDate;
  late TimeOfDay _reminderTime;
  late List<ContraceptionHistoryItem> _history;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex.clamp(0, 1);
    _selectedMethod = widget.initialSettings.method;
    _lastDate = widget.initialSettings.lastUsedOrIntercourseDate;
    _reminderTime = TimeOfDay(
      hour: widget.initialSettings.hour,
      minute: widget.initialSettings.minute,
    );
    _history = List<ContraceptionHistoryItem>.from(
      widget.initialSettings.history,
    );
  }

  Future<void> _pickLastDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _lastDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _lastDate = picked);
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _emitSettings(List<ContraceptionHistoryItem> updatedHistory) {
    widget.onSettingsChanged?.call(
      ContraceptionSettings(
        isConfigured: true,
        method: _selectedMethod,
        lastUsedOrIntercourseDate: _lastDate,
        hour: _reminderTime.hour,
        minute: _reminderTime.minute,
        history: updatedHistory,
      ),
    );
  }

  void _saveContraceptionSettings() {
    final now = DateTime.now();
    final newEntry = ContraceptionHistoryItem(
      id: now.microsecondsSinceEpoch.toString(),
      title: '${_selectedMethod.label} · ${_formatClock(_reminderTime)}',
      dateTime: now,
      status: HistoryStatus.selesai,
    );

    final updatedHistory = [newEntry, ..._history];

    setState(() => _history = updatedHistory);
    _emitSettings(updatedHistory);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _navy,
        content: Text(
          'Pengingat ${_selectedMethod.label} disimpan dan dicatat ke riwayat.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _toggleHistoryStatus(int index) {
    final current = _history[index];
    final nextStatus = current.status == HistoryStatus.selesai
        ? HistoryStatus.terlewat
        : HistoryStatus.selesai;

    final updatedList = List<ContraceptionHistoryItem>.from(_history);
    updatedList[index] = current.copyWith(status: nextStatus);

    setState(() => _history = updatedList);
    _emitSettings(updatedList);
  }

  String _formatClock(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatFullDate(DateTime d) {
    const months = [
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
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: Column(
        children: [
          WaktuPencegahanDetailHeader(
            selectedTab: _selectedTab,
            onTabChanged: (index) => setState(() => _selectedTab = index),
          ),
          Expanded(
            child: _selectedTab == 0
                ? WaktuPencegahanBerhubunganTab(schedule: widget.schedule)
                : WaktuPencegahanKontrasepsiTab(
                    selectedMethod: _selectedMethod,
                    lastDate: _lastDate,
                    reminderTime: _reminderTime,
                    history: _history,
                    onMethodSelected: (m) =>
                        setState(() => _selectedMethod = m),
                    onPickLastDate: _pickLastDate,
                    onPickReminderTime: _pickReminderTime,
                    onSave: _saveContraceptionSettings,
                    onToggleHistoryStatus: _toggleHistoryStatus,
                    formatFullDate: _formatFullDate,
                    formatClock: _formatClock,
                  ),
          ),
        ],
      ),
    );
  }
}
