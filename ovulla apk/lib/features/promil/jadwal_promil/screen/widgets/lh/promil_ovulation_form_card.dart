import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/lh/promil_ovulation_palette.dart';

class PromilOvulationFormCard extends StatelessWidget {
  final String? scanPath;
  final OvulationLineLevel selectedLevel;
  final DateTime date;
  final TimeOfDay time;
  final VoidCallback onCancel;
  final VoidCallback onRescan;
  final ValueChanged<OvulationLineLevel> onSelectLevel;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final VoidCallback onSave;

  const PromilOvulationFormCard({
    super.key,
    required this.scanPath,
    required this.selectedLevel,
    required this.date,
    required this.time,
    required this.onCancel,
    required this.onRescan,
    required this.onSelectLevel,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.onSave,
  });

  static const Color _sheetBg = Color(0xFFF3F3F5);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _sheetBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PromilOvulationPalette.cardBorder),
      ),
      child: Column(
        children: [
          // Header: Membatalkan | Uji ovulasi | Oke
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
            child: Row(
              children: [
                _headerButton('Membatalkan', PromilOvulationPalette.navy, onCancel),
                Expanded(
                  child: Text(
                    'Uji ovulasi',
                    textAlign: TextAlign.center,
                    style: PromilOvulationPalette.font(15, FontWeight.w800),
                  ),
                ),
                _headerButton('Oke', PromilOvulationPalette.peakPink, onSave),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            child: Column(
              children: [
                _section(
                  title: 'Hasil tes',
                  trailing: TextButton(
                    onPressed: onRescan,
                    child: Text(
                      'Scan Ulang',
                      style: PromilOvulationPalette.font(
                        12,
                        FontWeight.w700,
                        color: PromilOvulationPalette.peakPink,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      if (scanPath != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(scanPath!),
                            width: double.infinity,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Row(
                        children: [
                          for (final level in OvulationLineLevel.values)
                            Expanded(
                              child: _OvulationLevelOption(
                                level: level,
                                selected: selectedLevel == level,
                                onTap: () => onSelectLevel(level),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _section(
                  title: 'Waktu',
                  child: _DateTimeWheel(
                    date: date,
                    time: time,
                    onDateChanged: onDateChanged,
                    onTimeChanged: onTimeChanged,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton(String label, Color color, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      child: Text(
        label,
        style: PromilOvulationPalette.font(14, FontWeight.w600, color: color),
      ),
    );
  }

  Widget _section({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Text(
                  title,
                  style: PromilOvulationPalette.font(14.5, FontWeight.w800),
                ),
                const Spacer(),
                if (trailing != null) trailing,
              ],
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _OvulationLevelOption extends StatelessWidget {
  final OvulationLineLevel level;
  final bool selected;
  final VoidCallback onTap;

  const _OvulationLevelOption({
    required this.level,
    required this.selected,
    required this.onTap,
  });

  static const Color _checkGreen = Color(0xFF00C48C);

  @override
  Widget build(BuildContext context) {
    const pink = PromilOvulationPalette.peakPink;

    // Garis tes (kiri): tidak ada = rendah, muda = tinggi, pekat = puncak.
    final Color testLine = switch (level) {
      OvulationLineLevel.rendah => Colors.transparent,
      OvulationLineLevel.puncak => Color.lerp(pink, Colors.black, 0.2)!,
      _ => pink.withValues(alpha: 0.65),
    };

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              width: 62,
              height: 62,
              child: Stack(
                children: [
                  Container(
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: PromilOvulationPalette.pinkSoft,
                      shape: BoxShape.circle,
                    ),
                    child: _strip(testLine, pink),
                  ),
                  if (selected)
                    Positioned(
                      right: 0,
                      bottom: 2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _checkGreen,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              level.label,
              textAlign: TextAlign.center,
              style: PromilOvulationPalette.font(12.5, FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _strip(Color testLine, Color controlLine) {
    return Container(
      width: 36,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: PromilOvulationPalette.cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(width: 5, color: testLine),
          const SizedBox(width: 6),
          Container(width: 5, color: controlLine),
          const SizedBox(width: 7),
        ],
      ),
    );
  }
}

/// Roda pilih tanggal, jam, dan menit.
class _DateTimeWheel extends StatefulWidget {
  final DateTime date;
  final TimeOfDay time;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const _DateTimeWheel({
    required this.date,
    required this.time,
    required this.onDateChanged,
    required this.onTimeChanged,
  });

  @override
  State<_DateTimeWheel> createState() => _DateTimeWheelState();
}

class _DateTimeWheelState extends State<_DateTimeWheel> {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  static const double _itemHeight = 38;

  late final List<DateTime> _dates;
  late final FixedExtentScrollController _dateController;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    final selected = DateUtils.dateOnly(widget.date);
    final today = DateUtils.dateOnly(DateTime.now());
    var first = DateUtils.addDaysToDate(today, -60);
    if (selected.isBefore(first)) first = selected;
    final last = selected.isAfter(today) ? selected : today;

    _dates = [
      for (var d = first; !d.isAfter(last); d = DateUtils.addDaysToDate(d, 1)) d,
    ];
    _hour = widget.time.hour;
    _minute = widget.time.minute;
    _dateController = FixedExtentScrollController(
      initialItem: _dates.indexWhere((d) => DateUtils.isSameDay(d, selected)),
    );
    _hourController = FixedExtentScrollController(initialItem: _hour);
    _minuteController = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _dateController.dispose();
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String two(int v) => v.toString().padLeft(2, '0');

    return SizedBox(
      height: _itemHeight * 5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sorotan baris terpilih
          Container(
            height: _itemHeight,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F5),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Row(
            children: [
              Expanded(
                flex: 5,
                child: _wheel(
                  controller: _dateController,
                  labels: [
                    for (final d in _dates)
                      '${d.day} ${_months[d.month - 1]} ${d.year}',
                  ],
                  onChanged: (i) => widget.onDateChanged(_dates[i]),
                ),
              ),
              Expanded(
                flex: 2,
                child: _wheel(
                  controller: _hourController,
                  labels: List.generate(24, two),
                  looping: true,
                  onChanged: (i) {
                    _hour = i;
                    widget.onTimeChanged(
                      TimeOfDay(hour: _hour, minute: _minute),
                    );
                  },
                ),
              ),
              Text(':', style: PromilOvulationPalette.font(18, FontWeight.w800)),
              Expanded(
                flex: 2,
                child: _wheel(
                  controller: _minuteController,
                  labels: List.generate(60, two),
                  looping: true,
                  onChanged: (i) {
                    _minute = i;
                    widget.onTimeChanged(
                      TimeOfDay(hour: _hour, minute: _minute),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required List<String> labels,
    required ValueChanged<int> onChanged,
    bool looping = false,
  }) {
    return CupertinoPicker(
      scrollController: controller,
      itemExtent: _itemHeight,
      looping: looping,
      squeeze: 1.1,
      diameterRatio: 1.6,
      selectionOverlay: const SizedBox.shrink(),
      onSelectedItemChanged: onChanged,
      children: [
        for (final label in labels)
          Center(
            child: Text(
              label,
              style: PromilOvulationPalette.font(15.5, FontWeight.w700),
            ),
          ),
      ],
    );
  }
}