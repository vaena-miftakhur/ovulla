import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

const Color _kBrandPink = Color(0xFFFD36AB);
const Color _kTextNavy = Color(0xFF1E3A5F);
const Color _kSubtextNavy = Color(0xFF5A7391);
const Color _kMutedWheelText = Color(0xFF9BB0C7);

/// Progress bar terputus dengan aksen pink lembut
class SegmentedProgressBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;

  const SegmentedProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  Widget build(BuildContext context) {
    final inactiveColor = _kBrandPink.withValues(alpha: 0.18);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        children: List.generate(totalSteps, (index) {
          final isFilled = index <= currentStep;
          return Expanded(
            child: Container(
              height: 5,
              margin: EdgeInsets.only(right: index == totalSteps - 1 ? 0 : 6),
              decoration: BoxDecoration(
                color: isFilled ? _kBrandPink : inactiveColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Kotak pertanyaan bergradasi pink
class _QuestionCard extends StatelessWidget {
  final String title;
  final String subtitle;

  const _QuestionCard({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_kBrandPink, Color(0xFFE61E95)],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFB81275), width: 1.2),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card dasar putih untuk area jawaban
class _AnswerShellCard extends StatelessWidget {
  final Widget child;

  const _AnswerShellCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Wheel gulir vertikal tanpa card dengan jumlah baris yang bisa diatur
class _CleanWheel extends StatefulWidget {
  final int itemCount;
  final int initialIndex;
  final int? selectedIndex;
  final String Function(int index) labelBuilder;
  final ValueChanged<int> onSelectedIndexChanged;
  final double width;
  final double height;
  final double itemExtent;
  final double diameterRatio;
  final double perspective;
  final double selectedFontSize;
  final double normalFontSize;

  const _CleanWheel({
    required this.itemCount,
    required this.initialIndex,
    required this.selectedIndex,
    required this.labelBuilder,
    required this.onSelectedIndexChanged,
    required this.width,
    required this.height,
    required this.itemExtent,
    this.diameterRatio = 1.5,
    this.perspective = 0.002,
    this.selectedFontSize = 21,
    this.normalFontSize = 16.5,
  });

  @override
  State<_CleanWheel> createState() => _CleanWheelState();
}

class _CleanWheelState extends State<_CleanWheel> {
  late final FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    final safeInitial = widget.initialIndex.clamp(0, widget.itemCount - 1);
    _controller = FixedExtentScrollController(initialItem: safeInitial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex = widget.selectedIndex;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: widget.itemExtent,
        diameterRatio: widget.diameterRatio,
        perspective: widget.perspective,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: widget.onSelectedIndexChanged,
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.itemCount,
          builder: (context, index) {
            final isSelected = activeIndex == index;
            return Center(
              child: Text(
                widget.labelBuilder(index),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: isSelected
                      ? widget.selectedFontSize
                      : widget.normalFontSize,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                  color: isSelected ? _kBrandPink : _kMutedWheelText,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Step Tanggal Lahir
class BirthDateCardsStep extends StatefulWidget {
  final String title;
  final String subtitle;
  final DateTime? selectedDate;
  final int minYear;
  final int maxYear;
  final ValueChanged<DateTime?> onDateChanged;

  const BirthDateCardsStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selectedDate,
    this.minYear = 1950,
    this.maxYear = 2027,
    required this.onDateChanged,
  });

  @override
  State<BirthDateCardsStep> createState() => _BirthDateCardsStepState();
}

class _BirthDateCardsStepState extends State<BirthDateCardsStep> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  int? _day;
  int? _month;
  int? _year;

  @override
  void initState() {
    super.initState();
    final d = widget.selectedDate;
    if (d != null) {
      _day = d.day;
      _month = d.month;
      _year = d.year;
    }
  }

  int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  void _emitDate({int? day, int? month, int? year}) {
    final nextDay = day ?? _day ?? 15;
    final nextMonth = month ?? _month ?? 6;
    final nextYear = year ?? _year ?? 1998;
    final maxDay = _daysInMonth(nextYear, nextMonth);
    final clampedDay = nextDay > maxDay ? maxDay : nextDay;

    _day = clampedDay;
    _month = nextMonth;
    _year = nextYear;

    if (mounted) setState(() {});
    widget.onDateChanged(DateTime(nextYear, nextMonth, clampedDay));
  }

  Widget _wheelLabel(String text) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _kSubtextNavy,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final yearCount = widget.maxYear - widget.minYear + 1;
    final defaultYearIndex = (yearCount * 0.6).round().clamp(0, yearCount - 1);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(title: widget.title, subtitle: widget.subtitle),
          const SizedBox(height: 18),
          Column(
            children: [
              Row(
                children: [
                  _wheelLabel('Tanggal'),
                  const SizedBox(width: 12),
                  _wheelLabel('Bulan'),
                  const SizedBox(width: 12),
                  _wheelLabel('Tahun'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _CleanWheel(
                      width: double.infinity,
                      height: 260,
                      itemExtent: 64,
                      diameterRatio: 1.1,
                      perspective: 0.004,
                      selectedFontSize: 23,
                      normalFontSize: 17.5,
                      itemCount: 31,
                      initialIndex: _day != null ? (_day! - 1).clamp(0, 30) : 14,
                      selectedIndex: _day != null ? (_day! - 1).clamp(0, 30) : null,
                      labelBuilder: (i) => (i + 1).toString().padLeft(2, '0'),
                      onSelectedIndexChanged: (i) => _emitDate(day: i + 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CleanWheel(
                      width: double.infinity,
                      height: 260,
                      itemExtent: 64,
                      diameterRatio: 1.1,
                      perspective: 0.004,
                      selectedFontSize: 23,
                      normalFontSize: 17.5,
                      itemCount: 12,
                      initialIndex: _month != null ? (_month! - 1).clamp(0, 11) : 5,
                      selectedIndex: _month != null ? (_month! - 1).clamp(0, 11) : null,
                      labelBuilder: (i) => _months[i],
                      onSelectedIndexChanged: (i) => _emitDate(month: i + 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CleanWheel(
                      width: double.infinity,
                      height: 260,
                      itemExtent: 64,
                      diameterRatio: 1.1,
                      perspective: 0.004,
                      selectedFontSize: 23,
                      normalFontSize: 17.5,
                      itemCount: yearCount,
                      initialIndex: _year != null
                          ? (_year! - widget.minYear).clamp(0, yearCount - 1)
                          : defaultYearIndex,
                      selectedIndex: _year != null
                          ? (_year! - widget.minYear).clamp(0, yearCount - 1)
                          : null,
                      labelBuilder: (i) => '${widget.minYear + i}',
                      onSelectedIndexChanged: (i) => _emitDate(year: widget.minYear + i),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Step gulir vertikal angka
class NumberWheelStep extends StatefulWidget {
  final String title;
  final String subtitle;
  final int minValue;
  final int maxValue;
  final int? selectedValue;
  final int? defaultValue;
  final String unitLabel;
  final ValueChanged<int> onChanged;

  const NumberWheelStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.minValue,
    required this.maxValue,
    required this.selectedValue,
    this.defaultValue,
    this.unitLabel = 'hari',
    required this.onChanged,
  });

  @override
  State<NumberWheelStep> createState() => _NumberWheelStepState();
}

class _NumberWheelStepState extends State<NumberWheelStep> {
  int get _itemCount => widget.maxValue - widget.minValue + 1;

  int _resolveNormalValue() {
    if (widget.defaultValue != null) {
      return widget.defaultValue!.clamp(widget.minValue, widget.maxValue);
    }
    if (widget.minValue <= 7 && widget.maxValue >= 7) return 7;
    return (widget.minValue + widget.maxValue) ~/ 2;
  }

  @override
  void initState() {
    super.initState();
    if (widget.selectedValue == null) {
      final normalVal = _resolveNormalValue();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.selectedValue == null) {
          widget.onChanged(normalVal);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeValue = widget.selectedValue ?? _resolveNormalValue();
    final activeIndex = (activeValue - widget.minValue).clamp(0, _itemCount - 1);

    const double itemExtent = 64;
    const double wheelHeight = itemExtent * 6;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(title: widget.title, subtitle: widget.subtitle),
          const SizedBox(height: 18),
          Center(
            child: _CleanWheel(
              width: double.infinity,
              height: wheelHeight,
              itemExtent: itemExtent,
              diameterRatio: 2.8,
              selectedFontSize: 23,
              normalFontSize: 17.5,
              itemCount: _itemCount,
              initialIndex: activeIndex,
              selectedIndex: activeIndex,
              labelBuilder: (index) =>
                  '${widget.minValue + index} ${widget.unitLabel}',
              onSelectedIndexChanged: (index) {
                widget.onChanged(widget.minValue + index);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Step Kalender untuk Hari Terakhir Menstruasi
class PeriodCalendarStep extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<DateTime> selectedDates;
  final ValueChanged<List<DateTime>> onDatesChanged;

  const PeriodCalendarStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selectedDates,
    required this.onDatesChanged,
  });

  @override
  State<PeriodCalendarStep> createState() => _PeriodCalendarStepState();
}

class _PeriodCalendarStepState extends State<PeriodCalendarStep> {
  late DateTime _displayedMonth;

  static const List<String> _monthNames = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static const List<String> _dayHeaders = [
    'MIN', 'SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final initial = widget.selectedDates.isNotEmpty
        ? widget.selectedDates.last
        : now;
    _displayedMonth = DateTime(initial.year, initial.month, 1);
  }

  void _changeMonth(int offset) {
    final now = DateTime.now();
    final maxMonth = DateTime(now.year, now.month, 1);
    final next = DateTime(_displayedMonth.year, _displayedMonth.month + offset, 1);
    if (next.isAfter(maxMonth)) return;
    setState(() => _displayedMonth = next);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  void _toggleDate(DateTime tappedDate) {
    final updated = List<DateTime>.from(widget.selectedDates);
    final existingIndex = updated.indexWhere((d) => _isSameDay(d, tappedDate));

    if (existingIndex != -1) {
      updated.removeAt(existingIndex);
    } else {
      final sameMonthDates =
          updated.where((d) => _isSameMonth(d, tappedDate)).toList()
            ..sort((a, b) => a.compareTo(b));

      if (sameMonthDates.length >= 2) {
        final oldestInMonth = sameMonthDates.first;
        updated.removeWhere((d) => _isSameDay(d, oldestInMonth));
      }
      updated.add(tappedDate);
    }

    updated.sort((a, b) => a.compareTo(b));
    widget.onDatesChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isCurrentMonth =
        _displayedMonth.year == now.year && _displayedMonth.month == now.month;

    final firstWeekdayIndex = _displayedMonth.weekday % 7;
    final totalDays = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(title: widget.title, subtitle: widget.subtitle),
          const SizedBox(height: 18),
          _AnswerShellCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_monthNames[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: _kTextNavy,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left, color: _kBrandPink),
                          onPressed: () => _changeMonth(-1),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.chevron_right,
                            color: isCurrentMonth ? Colors.grey.shade300 : _kBrandPink,
                          ),
                          onPressed: isCurrentMonth ? null : () => _changeMonth(1),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: _dayHeaders
                      .map(
                        (d) => Expanded(
                          child: Center(
                            child: Text(
                              d,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _kSubtextNavy,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: firstWeekdayIndex + totalDays,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 4,
                    mainAxisExtent: 48,
                  ),
                  itemBuilder: (context, index) {
                    if (index < firstWeekdayIndex) return const SizedBox.shrink();
                    final dayNumber = index - firstWeekdayIndex + 1;
                    final date = DateTime(
                      _displayedMonth.year,
                      _displayedMonth.month,
                      dayNumber,
                    );
                    final isFuture = date.isAfter(today);
                    final isSelected = widget.selectedDates.any(
                      (d) => _isSameDay(d, date),
                    );

                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: isFuture ? null : () => _toggleDate(date),
                      child: Column(
                        children: [
                          Text(
                            '$dayNumber',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight:
                                  isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: isFuture
                                  ? Colors.grey[300]
                                  : (isSelected ? _kBrandPink : _kTextNavy),
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected ? _kBrandPink : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? _kBrandPink
                                    : _kMutedWheelText.withValues(
                                        alpha: isFuture ? 0.25 : 0.7,
                                      ),
                                width: 1.5,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Step Skrining Intensitas Kram / Nyeri Perut Menstruasi
class MenstrualPainStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? selectedLevel;
  final ValueChanged<String> onChanged;

  const MenstrualPainStep({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selectedLevel,
    required this.onChanged,
  });

  static const List<Map<String, String>> _options = [
    {
      'value': 'none',
      'headline': 'Tidak Pernah',
      'desc': 'Nyaris tanpa nyeri.',
    },
    {
      'value': 'mild',
      'headline': 'Ringan',
      'desc': 'Masih nyaman beraktivitas.',
    },
    {
      'value': 'moderate',
      'headline': 'Sedang',
      'desc': 'Butuh kompres atau obat.',
    },
    {
      'value': 'severe',
      'headline': 'Berat',
      'desc': 'Sangat mengganggu aktivitas.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(title: title, subtitle: subtitle),
          const SizedBox(height: 18),
          Column(
            children: _options.map((item) {
              final value = item['value']!;
              final isSelected = selectedLevel == value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => onChanged(value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? _kBrandPink : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? Colors.white : Colors.transparent,
                            border: Border.all(
                              color: isSelected ? Colors.white : _kMutedWheelText,
                              width: 1.8,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check,
                                  size: 16, color: _kBrandPink)
                              : null,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['headline']!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected ? Colors.white : _kTextNavy,
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item['desc']!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected
                                      ? Colors.white
                                      : _kSubtextNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Step Input Tinggi Badan & Berat Badan dengan Perhitungan BMI Otomatis
class BmiInputStep extends StatefulWidget {
  final String title;
  final String subtitle;
  final double? initialHeightCm;
  final double? initialWeightKg;
  final void Function(
    double? heightCm,
    double? weightKg,
    double? bmi,
    String? category,
  ) onChanged;

  const BmiInputStep({
    super.key,
    required this.title,
    required this.subtitle,
    this.initialHeightCm,
    this.initialWeightKg,
    required this.onChanged,
  });

  @override
  State<BmiInputStep> createState() => _BmiInputStepState();
}

class _BmiInputStepState extends State<BmiInputStep> {
  static const int _minHeight = 80;
  static const int _maxHeight = 250;
  static const int _minWeight = 20;
  static const int _maxWeight = 300;

  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

  // null = belum diisi atau di luar batas wajar
  double? _height;
  double? _weight;

  double? _bmi;
  String? _category;

  @override
  void initState() {
    super.initState();
    _heightController =
        TextEditingController(text: _clean(widget.initialHeightCm));
    _weightController =
        TextEditingController(text: _clean(widget.initialWeightKg));
    _height = widget.initialHeightCm;
    _weight = widget.initialWeightKg;
    _computeBmi();
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String _clean(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  double? _parse(String text, int min, int max) {
    final value = double.tryParse(text.replaceAll(',', '.'));
    if (value == null || value < min || value > max) return null;
    return value;
  }

  String _classifyBmi(double bmi) {
    if (bmi < 18.5) return 'Berat Badan Kurang';
    if (bmi <= 22.9) return 'Berat Badan Normal';
    if (bmi <= 24.9) return 'Kelebihan Berat Badan';
    return 'Obesitas';
  }

  Color _categoryColor(double bmi) {
    if (bmi < 18.5) return const Color(0xFF3B82F6);
    if (bmi <= 22.9) return const Color(0xFF16A34A);
    if (bmi <= 24.9) return const Color(0xFFD97706);
    return const Color(0xFFDC2626);
  }

  void _computeBmi() {
    if (_height == null || _weight == null) {
      _bmi = null;
      _category = null;
      return;
    }
    final heightM = _height! / 100.0;
    _bmi = double.parse((_weight! / (heightM * heightM)).toStringAsFixed(1));
    _category = _classifyBmi(_bmi!);
  }

  void _onInputChanged() {
    setState(() {
      _height = _parse(_heightController.text, _minHeight, _maxHeight);
      _weight = _parse(_weightController.text, _minWeight, _maxWeight);
      _computeBmi();
    });
    widget.onChanged(_height, _weight, _bmi, _category);
  }

  Widget _panel({
    required String label,
    required Widget visual,
    required Widget input,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: _kSubtextNavy,
            ),
          ),
          const SizedBox(height: 16),
          FittedBox(fit: BoxFit.scaleDown, child: visual),
          const SizedBox(height: 8),
          input,
        ],
      ),
    );
  }

  TextStyle _numberStyle(double size, Color color) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: color,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Tempat user mengetik angka
  Widget _numberInput({
    required TextEditingController controller,
    required String hint,
    required String unit,
  }) {
    final line = UnderlineInputBorder(
      borderSide: BorderSide(
        color: _kBrandPink.withValues(alpha: 0.4),
        width: 2,
      ),
    );

    return SizedBox(
      width: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                LengthLimitingTextInputFormatter(5),
              ],
              onChanged: (_) => _onInputChanged(),
              style: _numberStyle(28, _kSubtextNavy),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: _numberStyle(
                  28,
                  _kMutedWheelText.withValues(alpha: 0.6),
                ),
                isDense: true,
                filled: false,
                contentPadding: const EdgeInsets.only(bottom: 4),
                enabledBorder: line,
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: _kBrandPink, width: 2),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(unit, style: _numberStyle(13, const Color(0xFFC2167A))),
        ],
      ),
    );
  }

  /// Visualisasi tinggi badan (hanya tampilan)
  Widget _heightVisual() {
    final current = (_height ?? 160).round();

    Widget small(int value) =>
        Text('$value', style: _numberStyle(12, _kSubtextNavy));

    return Container(
      width: 130,
      height: 76,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFF5CBB), width: 5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          small(current - 1),
          Text('$current', style: _numberStyle(22, _kSubtextNavy)),
          Container(
            height: 2.5,
            width: 88,
            color: const Color(0xFFE8173D),
          ),
          small(current + 1),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _QuestionCard(title: widget.title, subtitle: widget.subtitle),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _panel(
                label: 'Tinggi Badan',
                visual: _heightVisual(),
                input: _numberInput(
                  controller: _heightController,
                  hint: '160',
                  unit: 'cm',
                ),
              ),
              const SizedBox(width: 12),
              _panel(
                label: 'Berat Badan',
                visual: CustomPaint(
                  size: const Size(130, 76),
                  painter: _WeightGaugePainter(_weight ?? 55),
                ),
                input: _numberInput(
                  controller: _weightController,
                  hint: '55',
                  unit: 'kg',
                ),
              ),
            ],
          ),
          if (_bmi != null && _category != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _categoryColor(_bmi!).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _categoryColor(_bmi!).withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimasi BMI Kamu',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _kSubtextNavy,
                          ),
                        ),
                        Text(
                          _category!,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _categoryColor(_bmi!),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    _bmi!.toStringAsFixed(1),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: _categoryColor(_bmi!),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Meteran setengah lingkaran untuk berat badan
class _WeightGaugePainter extends CustomPainter {
  final double weight;

  const _WeightGaugePainter(this.weight);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 6);
    final radius = math.min(size.width / 2, size.height - 6) - 3;

    final dial = Path()
      ..addArc(Rect.fromCircle(center: center, radius: radius), math.pi, math.pi)
      ..close();
    canvas.drawPath(dial, Paint()..color = Colors.white);
    canvas.drawPath(
      dial,
      Paint()
        ..color = const Color(0xFFFF5CBB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );

    Offset point(double angle, double r) =>
        center + Offset(math.cos(angle) * r, math.sin(angle) * r);

    for (var i = 1; i < 16; i++) {
      final angle = math.pi + math.pi * i / 16;
      final major = i.isOdd;
      canvas.drawLine(
        point(angle, radius - (major ? 16 : 12)),
        point(angle, radius - 7),
        Paint()
          ..color = major ? const Color(0xFFC2167A) : const Color(0xFFFF8FCF)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Skala jarum 20–180 kg
    final t = ((weight - 20) / 160).clamp(0.0, 1.0);
    canvas.drawLine(
      center,
      point(math.pi + math.pi * t, radius - 10),
      Paint()
        ..color = const Color(0xFF0C1838)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 6, Paint()..color = const Color(0xFF0C1838));
  }

  @override
  bool shouldRepaint(_WeightGaugePainter oldDelegate) =>
      oldDelegate.weight != weight;
}