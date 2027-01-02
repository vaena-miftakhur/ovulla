import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';
import 'package:ovulla/features/shared_features/calendar/widgets/calendar_month_grid.dart';

class CalendarScreen extends StatefulWidget {
  final Map<String, dynamic>? questionnaireData;
  final ValueChanged<Map<String, dynamic>>? onCycleDataUpdated;

  const CalendarScreen({
    super.key,
    this.questionnaireData,
    this.onCycleDataUpdated,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const Color _titleBlack = Color(0xFF111111);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _brandPink = Color(0xFFFD36AB);
  // 64 header bulan + 340 grid + 32 ruang yang tertutup sheet
  static const double _calendarHeight = 436;
  static const Color _fertileGreen = Color(0xFF16A34A);
  static const Color _overdueGrey = Color(0xFF6B7280);

  static const List<String> _monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static final DateTime _minMonth = DateTime(2025, 1, 1);

  late final List<DateTime> _months;
  late final PageController _pageController;
  late int _currentMonthIndex;
  late int _currentPage;
  late DateTime _selectedDate;
  late MenstrualCycleRecord _record;

  // Mode pilih hari pertama menstruasi setelah klik tombol '+'
  bool _isSelectionMode = false;
  DateTime? _draftStartDate;

  // Sheet bawah: ciut (ringkasan saja) atau ditarik (semua teks)
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  bool _sheetExpanded = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentMonthStart = DateTime(now.year, now.month, 1);

    final monthsBack =
        (currentMonthStart.year - _minMonth.year) * 12 +
        (currentMonthStart.month - _minMonth.month);
    final safeMonthsBack = monthsBack < 0 ? 0 : monthsBack;
    const monthsForward = 6;

    _currentMonthIndex = safeMonthsBack;
    final totalMonths = safeMonthsBack + 1 + monthsForward;

    _months = List.generate(totalMonths, (i) {
      final offset = i - _currentMonthIndex;
      return DateTime(
        currentMonthStart.year,
        currentMonthStart.month + offset,
        1,
      );
    });

    _currentPage = _currentMonthIndex;
    _pageController = PageController(initialPage: _currentMonthIndex);
    _selectedDate = today;
    _record = MenstrualCycleRecord.fromQuestionnaire(_cycleData);
  }

  // Data terbaru: dari store, kalau kosong dari halaman pemanggil
  Map<String, dynamic>? get _cycleData =>
      CycleDataStore.data.value ?? widget.questionnaireData;

  @override
  void dispose() {
    _pageController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  String _formatMonthTitle(DateTime d) => '${_monthsId[d.month - 1]} ${d.year}';

  String _formatFullDate(DateTime d) =>
      '${d.day} ${_monthsId[d.month - 1]} ${d.year}';

  void _toggleSheet(double min, double max) {
    if (!_sheetController.isAttached) return;
    _sheetController.animateTo(
      _sheetExpanded ? min : max,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  void _enterPeriodSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _draftStartDate = _selectedDate;
    });
  }

  void _cancelPeriodSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _draftStartDate = null;
    });
  }

  void _savePeriodSelectionMode() {
    final start = _draftStartDate ?? _selectedDate;
    final data = CycleDataStore.addPeriodStart(
      _cycleData,
      start,
      _record.periodDuration,
    );
    final updated = MenstrualCycleRecord.fromQuestionnaire(data);

    setState(() {
      _record = updated;
      _selectedDate = start;
      _isSelectionMode = false;
      _draftStartDate = null;
    });

    widget.onCycleDataUpdated?.call(data);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Hari pertama haid dicatat (${_formatFullDate(start)}, durasi ${updated.periodDuration} hari).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final activeMonth = _months[_currentPage];

    final isSelectedActual = _record.isActualPeriodDate(_selectedDate);
    final isSelectedOverduePred =
        _LateAwareRecord(_record)
            .isOverduePredictedPeriodDate(_selectedDate, today);
    final isSelectedPredicted = _record.isPredictedPeriodDate(_selectedDate);
    final isSelectedFertile = _record.isFertileDate(_selectedDate);
    final overdueDays = _record.overdueDays(today);

    // Selama haid baru belum dicatat, hitungan tetap melanjutkan siklus lama
    // (hari ke-29, 30, dst.), tidak kembali ke hari ke-1.
    final selected = MenstrualCycleRecord.normalizeDate(_selectedDate);
    final daysSinceLast =
        selected.difference(_record.lastPeriodDate).inDays;
    final expectedNext = DateTime(
      _record.lastPeriodDate.year,
      _record.lastPeriodDate.month,
      _record.lastPeriodDate.day + _record.cycleLength,
    );
    final bool isLateNow =
        _record.hasLoggedPeriod && !today.isBefore(expectedNext);

    int? cycleDay = _record.cycleDayOf(_selectedDate);
    if (cycleDay != null && (isLateNow || !selected.isAfter(today))) {
      cycleDay = daysSinceLast + 1;
    }
    // Keterlambatan pada tanggal yang dipilih (hanya sampai hari ini)
    final int lateOnSelected =
        isLateNow && !selected.isAfter(today) && !selected.isBefore(expectedNext)
            ? selected.difference(expectedNext).inDays
            : -1;

    String statusLabel = 'Di luar Masa Haid & Subur';
    Color statusColor = _bodyGrey;
    if (isSelectedActual) {
      statusLabel = 'Fase Menstruasi (Tercatat)';
      statusColor = _brandPink;
    } else if (lateOnSelected >= 0) {
      statusLabel = lateOnSelected == 0
          ? 'Jadwal haid, belum dicatat'
          : 'Telat $lateOnSelected hari, belum dicatat';
      statusColor = _overdueGrey;
    } else if (isLateNow &&
        selected.isAfter(today) &&
        (isSelectedOverduePred || !isSelectedPredicted)) {
      statusLabel = 'Menunggu catatan haid baru';
      statusColor = _overdueGrey;
    } else if (isSelectedOverduePred) {
      statusLabel = 'Prediksi Terlewat (Belum Dicatat)';
      statusColor = _overdueGrey;
    } else if (isSelectedPredicted) {
      statusLabel = 'Prediksi Menstruasi';
      statusColor = _brandPink;
    } else if (isSelectedFertile) {
      statusLabel = 'Masa Subur';
      statusColor = _fertileGreen;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kalender',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _titleBlack,
                    ),
                  ),
                  if (_currentPage != _currentMonthIndex)
                    TextButton(
                      onPressed: () {
                        _pageController.animateToPage(
                          _currentMonthIndex,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        );
                      },
                      child: Text(
                        'Bulan Ini',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _brandPink,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Ruang untuk navbar melayang (tidak ada kalau halaman
                  // ini dibuka lewat push)
                  final double bottomSpace = math.max(
                    MediaQuery.of(context).padding.bottom,
                    Navigator.of(context).canPop() ? 0.0 : 88.0,
                  );
                  final double collapsed = 128 + bottomSpace;
                  final double minSize =
                      (collapsed / constraints.maxHeight).clamp(0.15, 0.6);
                  final double maxSize =
                      ((collapsed + 170) / constraints.maxHeight)
                          .clamp(minSize + 0.05, 0.92);

                  return Stack(
                    children: [
                      SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: collapsed - 28),
                        child: _buildCalendar(activeMonth),
                      ),
                      NotificationListener<DraggableScrollableNotification>(
                        onNotification: (n) {
                          final expanded = n.extent > n.minExtent + 0.02;
                          if (expanded != _sheetExpanded) {
                            setState(() => _sheetExpanded = expanded);
                          }
                          return false;
                        },
                        child: DraggableScrollableSheet(
                          controller: _sheetController,
                          initialChildSize: minSize,
                          minChildSize: minSize,
                          maxChildSize: maxSize,
                          snap: true,
                          builder: (context, scrollController) {
                            return Container(
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(34),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _brandPink.withValues(alpha: 0.16),
                                    blurRadius: 18,
                                    offset: const Offset(0, -6),
                                  ),
                                ],
                              ),
                              child: SingleChildScrollView(
                                controller: scrollController,
                                physics: const ClampingScrollPhysics(),
                                padding: EdgeInsets.fromLTRB(
                                    22, 0, 22, bottomSpace + 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Garis tarik (bisa juga diketuk)
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () =>
                                          _toggleSheet(minSize, maxSize),
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 12),
                                        alignment: Alignment.center,
                                        child: Container(
                                          width: 42,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFC2DD),
                                            borderRadius:
                                                BorderRadius.circular(2),
                                          ),
                                        ),
                                      ),
                                    ),
                                    _buildSummary(
                                      cycleDay: cycleDay,
                                      statusLabel: statusLabel,
                                      statusColor: statusColor,
                                    ),
                                    // Detail baru tampil saat sheet ditarik
                                    AnimatedOpacity(
                                      opacity: _sheetExpanded ? 1 : 0,
                                      duration:
                                          const Duration(milliseconds: 180),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (overdueDays > 0) ...[
                                            const SizedBox(height: 12),
                                            Text(
                                              'Kamu sudah telat $overdueDays hari dari prediksi haid. Yuk catat tanggal haid barumu lewat tombol + agar prediksi tetap akurat.',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: _titleBlack,
                                              ),
                                            ),
                                          ],
                                          const SizedBox(height: 18),
                                          const Wrap(
                                            spacing: 14,
                                            runSpacing: 8,
                                            children: [
                                              _LegendDot(
                                                type: CalendarMarkType.period,
                                                label: 'Menstruasi',
                                              ),
                                              _LegendDot(
                                                type: CalendarMarkType.predicted,
                                                label: 'Prediksi',
                                              ),
                                              _LegendDot(
                                                type: CalendarMarkType.fertile,
                                                label: 'Masa Subur',
                                              ),
                                              _LegendDot(
                                                type: CalendarMarkType.overdue,
                                                label: 'Telat / Belum Dicatat',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Bagian paling atas sheet yang selalu terlihat: ringkasan + tombol.
  Widget _buildSummary({
    required int? cycleDay,
    required String statusLabel,
    required Color statusColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatFullDate(_isSelectionMode
                    ? _draftStartDate ?? _selectedDate
                    : _selectedDate),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _titleBlack,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isSelectionMode
                    ? 'Pilih hari pertama haid, lalu tekan centang'
                    : cycleDay != null
                        ? 'Hari ke-$cycleDay dari siklus (${_record.cycleLength} hari)'
                        : 'Durasi haid ${_record.periodDuration} hari',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _bodyGrey,
                ),
              ),
              if (!_isSelectionMode) ...[
                const SizedBox(height: 2),
                Text(
                  statusLabel,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        if (_isSelectionMode) ...[
          FloatingActionButton.small(
            heroTag: null,
            tooltip: 'Batal',
            onPressed: _cancelPeriodSelectionMode,
            backgroundColor: Colors.white,
            foregroundColor: _titleBlack,
            elevation: 2,
            child: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 10),
        ],
        FloatingActionButton(
          // Tanpa animasi Hero supaya tidak tertinggal saat kembali
          heroTag: null,
          tooltip: _isSelectionMode ? 'Simpan' : 'Catat haid',
          onPressed: _isSelectionMode
              ? _savePeriodSelectionMode
              : _enterPeriodSelectionMode,
          backgroundColor: _brandPink,
          foregroundColor: Colors.white,
          elevation: 2,
          child: Icon(
            _isSelectionMode ? Icons.check_rounded : Icons.add_rounded,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildCalendar(DateTime activeMonth) {
    return Container(
      height: _calendarHeight,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFE0F0)),
      ),
      child: Column(
        children: [
          // Header bulan pink bermotif
          SizedBox(
            height: 64,
            child: ColoredBox(
              color: _brandPink,
              child: CustomPaint(
                painter: const _MonthMotifPainter(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: _currentPage > 0
                              ? () => _pageController.previousPage(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOut,
                                  )
                              : null,
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _formatMonthTitle(activeMonth),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: _currentPage < _months.length - 1
                              ? () => _pageController.nextPage(
                                    duration: const Duration(milliseconds: 240),
                                    curve: Curves.easeOut,
                                  )
                              : null,
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                ),
              ),
            ),
          ),

          // Grid tanggal
          SizedBox(
            height: 340,
            child: PageView.builder(
                    controller: _pageController,
                    itemCount: _months.length,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        child: CalendarMonthGrid(
                          month: _months[index],
                          selectedDate: _selectedDate,
                          // Saat telat, tetesan prediksi tampil abu-abu
                          record: _LateAwareRecord(_record),
                          isSelectionMode: _isSelectionMode,
                          draftPeriodStartDate: _draftStartDate,
                          onDateTap: (date) {
                            setState(() {
                              if (_isSelectionMode) {
                                _draftStartDate = date;
                              } else {
                                _selectedDate = date;
                              }
                            });
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Data siklus yang sama, tetapi kalau user sudah telat dan belum mencatat
/// haid baru, prediksi haid yang terlewat itu langsung abu-abu seluruhnya
/// (termasuk harinya yang belum lewat). Prediksi berikutnya tetap merah.
class _LateAwareRecord extends MenstrualCycleRecord {
  _LateAwareRecord(MenstrualCycleRecord r)
      : super(
          lastPeriodDate: r.lastPeriodDate,
          periodDuration: r.periodDuration,
          cycleLength: r.cycleLength,
          extraPeriodDates: r.extraPeriodDates,
          hasLoggedPeriod: r.hasLoggedPeriod,
        );

  @override
  bool isOverduePredictedPeriodDate(DateTime date, DateTime today) {
    final now = MenstrualCycleRecord.normalizeDate(today);
    final target = MenstrualCycleRecord.normalizeDate(date);
    if (!isPredictedPeriodDate(target)) return false;

    final expected = DateTime(
      lastPeriodDate.year,
      lastPeriodDate.month,
      lastPeriodDate.day + cycleLength,
    );
    final missedEnd = DateTime(
      expected.year,
      expected.month,
      expected.day + periodDuration,
    );
    final inMissedPeriod = now.isAfter(expected) &&
        !target.isBefore(expected) &&
        target.isBefore(missedEnd);
    return inMissedPeriod || target.isBefore(now);
  }
}

class _LegendDot extends StatelessWidget {
  final CalendarMarkType type;
  final String label;

  const _LegendDot({required this.type, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CalendarMark(type: type, size: 18),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

/// Motif ulir dan kepingan salju pada header bulan
class _MonthMotifPainter extends CustomPainter {
  const _MonthMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (final x in [0.16, 0.84]) {
      final c = Offset(size.width * x, size.height * 0.5);
      final path = Path()..moveTo(c.dx, c.dy);
      for (var t = 0.02; t <= 1.0; t += 0.02) {
        final angle = t * 3.5 * 3.14159 * (x < 0.5 ? -1 : 1);
        final offset = Offset.fromDirection(angle, 38 * t);
        path.lineTo(c.dx + offset.dx, c.dy + offset.dy);
      }
      canvas.drawPath(path, swirl);
    }

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    for (final p in const [
      Offset(0.04, 0.22),
      Offset(0.28, 0.72),
      Offset(0.36, 0.2),
      Offset(0.66, 0.78),
      Offset(0.74, 0.24),
      Offset(0.96, 0.74),
    ]) {
      final c = Offset(size.width * p.dx, size.height * p.dy);
      for (var k = 0; k < 3; k++) {
        final d = Offset.fromDirection(k * 3.14159 / 3, 4.5);
        canvas.drawLine(c - d, c + d, snow);
      }
    }
  }

  @override
  bool shouldRepaint(_MonthMotifPainter oldDelegate) => false;
}