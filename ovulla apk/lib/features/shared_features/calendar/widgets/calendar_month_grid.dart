import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class CalendarMonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDate;
  final MenstrualCycleRecord record;
  final ValueChanged<DateTime> onDateTap;
  final bool isSelectionMode;
  final DateTime? draftPeriodStartDate;

  const CalendarMonthGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.record,
    required this.onDateTap,
    this.isSelectionMode = false,
    this.draftPeriodStartDate,
  });

  static const Color _titleBlack = Color(0xFF111111);
  static const Color _bodyGrey = Color(0xFF6B7280);
  static const Color _brandPink = Color(0xFFFD36AB);

  static const List<String> _dayHeaders = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  bool _isDraftPeriod(DateTime date) {
    if (draftPeriodStartDate == null) return false;
    final start = MenstrualCycleRecord.normalizeDate(draftPeriodStartDate!);
    final endExclusive = start.add(Duration(days: record.periodDuration));
    return !date.isBefore(start) && date.isBefore(endExclusive);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmpty = firstDayOfMonth.weekday - 1;

    final totalCells = leadingEmpty + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    // Tinggi baris mengikuti ruang yang ada, jadi 6 baris pun tidak overflow
    return Column(
      children: [
        Row(
          children: _dayHeaders
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _bodyGrey,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            children: List.generate(rowCount, (rowIndex) {
              return Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(7, (colIndex) {
                    final cellIndex = rowIndex * 7 + colIndex;
                    final dayNumber = cellIndex - leadingEmpty + 1;

                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const Expanded(child: SizedBox.shrink());
                    }

                    final cellDate =
                        DateTime(month.year, month.month, dayNumber);
                    return Expanded(child: _buildCell(cellDate, today));
                  }),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildCell(DateTime cellDate, DateTime today) {
    final isToday = cellDate == today;
    final isSelected = !isSelectionMode && cellDate == selectedDate;
    final isDraftStart =
        isSelectionMode && draftPeriodStartDate == cellDate;

    CalendarMarkType? mark;
    if (isSelectionMode) {
      if (isDraftStart) {
        mark = CalendarMarkType.period;
      } else if (_isDraftPeriod(cellDate)) {
        mark = CalendarMarkType.predicted;
      }
    } else if (record.isActualPeriodDate(cellDate)) {
      mark = CalendarMarkType.period;
    } else if (record.isOverduePredictedPeriodDate(cellDate, today)) {
      mark = CalendarMarkType.overdue;
    } else if (record.isPredictedPeriodDate(cellDate)) {
      mark = CalendarMarkType.predicted;
    } else if (record.isFertileDate(cellDate)) {
      mark = CalendarMarkType.fertile;
    }

    return InkWell(
      onTap: () => onDateTap(cellDate),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFE6F5) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: isSelected || (isToday && !isDraftStart)
              ? Border.all(color: _brandPink, width: 1.6)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CalendarMark(
                  type: mark,
                  label: '${cellDate.day}',
                  textColor: _titleBlack,
                ),
              ),
            ),
            if (isSelectionMode)
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDraftStart ? _brandPink : Colors.transparent,
                  border: Border.all(color: _brandPink, width: 1.2),
                ),
                child: isDraftStart
                    ? const Icon(
                        Icons.check_rounded,
                        size: 8,
                        color: Colors.white,
                      )
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}

/// Jenis penanda tanggal
enum CalendarMarkType { period, predicted, overdue, fertile }

/// Tanda tanggal: tetesan darah (haid) atau bunga (masa subur).
/// Juga dipakai untuk keterangan warna di bawah kalender.
class CalendarMark extends StatelessWidget {
  final CalendarMarkType? type;
  final String label;
  final Color textColor;
  final double size;

  const CalendarMark({
    super.key,
    required this.type,
    this.label = '',
    this.textColor = const Color(0xFF111111),
    this.size = 44,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      CalendarMarkType.period => Colors.white,
      CalendarMarkType.predicted => const Color(0xFF9F1239),
      CalendarMarkType.overdue => const Color(0xFF4B5563),
      CalendarMarkType.fertile => const Color(0xFF15803D),
      null => textColor,
    };
    final isDrop = type != null && type != CalendarMarkType.fertile;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MarkPainter(type),
        child: label.isEmpty
            ? null
            : Padding(
                // Angka pada tetesan diturunkan ke bagian yang bulat
                padding: EdgeInsets.only(top: isDrop ? 9 : 0),
                child: Center(
                  child: Text(
                    label,
                    textScaler: TextScaler.noScaling,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  final CalendarMarkType? type;

  const _MarkPainter(this.type);

  static const Color _red = Color(0xFFE11D48);

  @override
  void paint(Canvas canvas, Size size) {
    if (type == null) return;
    canvas.scale(size.width / 44, size.height / 44);

    if (type == CalendarMarkType.fertile) {
      // Bunga: enam kelopak mengelilingi bagian tengah
      final petal = Paint()..color = const Color(0xFF86EFAC);
      for (var i = 0; i < 6; i++) {
        final offset = Offset.fromDirection(i * 3.14159 / 3 - 1.5708, 12.5);
        canvas.drawCircle(const Offset(22, 22) + offset, 9, petal);
      }
      canvas.drawCircle(
        const Offset(22, 22),
        11.5,
        Paint()..color = const Color(0xFFFEF9C3),
      );
      return;
    }

    final drop = Path()
      ..moveTo(22, 1)
      ..cubicTo(28, 10, 39, 18, 39, 27)
      ..arcToPoint(const Offset(5, 27), radius: const Radius.circular(17))
      ..cubicTo(5, 18, 16, 10, 22, 1)
      ..close();

    final fill = switch (type) {
      CalendarMarkType.period => _red,
      CalendarMarkType.predicted => const Color(0xFFFFE4E6),
      _ => const Color(0xFFE5E7EB),
    };
    canvas.drawPath(drop, Paint()..color = fill);

    if (type == CalendarMarkType.period) {
      // Kilau kecil
      canvas.drawCircle(
        const Offset(11, 27),
        2.2,
        Paint()..color = Colors.white.withValues(alpha: 0.6),
      );
    } else {
      canvas.drawPath(
        drop,
        Paint()
          ..color = type == CalendarMarkType.predicted
              ? _red
              : const Color(0xFF6B7280)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.type != type;
}