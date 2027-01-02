import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/masa_subur/promil_intercourse_shared.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class PromilIntercourseTab extends StatefulWidget {
  final PromilScheduleData schedule;

  const PromilIntercourseTab({super.key, required this.schedule});

  @override
  State<PromilIntercourseTab> createState() => _PromilIntercourseTabState();
}

class _PromilIntercourseTabState extends State<PromilIntercourseTab> {
  static const List<String> _dayShort = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _fullMonths = [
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

  // Saran paling penting saja
  static const List<(String, String)> _tips = [
    ('Minum asam folat', '400 mcg setiap hari, mulai minimal 1 bulan sebelum hamil.'),
    ('Berhubungan di masa subur', 'Lakukan tiap 1–2 hari selama masa subur.'),
    ('Stop rokok dan alkohol', 'Berlaku untuk istri dan suami.'),
    ('Jaga pola hidup', 'Makan bergizi, aktif bergerak, dan jaga berat badan ideal.'),
    ('Periksa kesehatan berdua', 'Cek ke bidan atau dokter sebelum dan selama promil.'),
  ];

  DateTime _norm(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Masa subur yang sedang berjalan, atau yang berikutnya. Aturannya sama
  /// persis dengan tanda masa subur di kalender.
  List<DateTime> _fertileWindow(MenstrualCycleRecord record) {
    final today = _norm(DateTime.now());
    DateTime shift(DateTime d, int days) =>
        DateTime(d.year, d.month, d.day + days);

    var day = today;
    for (var i = 0; i < record.cycleLength * 2; i++) {
      if (record.isFertileDate(day)) break;
      day = shift(day, 1);
    }
    if (!record.isFertileDate(day)) return const [];

    // Mundur ke hari subur pertama, lalu kumpulkan sampai selesai
    while (record.isFertileDate(shift(day, -1))) {
      day = shift(day, -1);
    }
    final dates = <DateTime>[];
    while (record.isFertileDate(day) && dates.length < 10) {
      dates.add(day);
      day = shift(day, 1);
    }
    return dates;
  }

  /// Puncak: hari perkiraan ovulasi dan satu hari sebelumnya.
  bool _isPeak(DateTime date, MenstrualCycleRecord record) {
    final length = record.cycleLength;
    final ovulationOffset = (length - 14).clamp(10, length - 2) - 1;
    final diff = _norm(date).difference(_norm(record.lastPeriodDate)).inDays;
    if (diff < 0) return false;
    final offset = diff % length;
    return offset == ovulationOffset || offset == ovulationOffset - 1;
  }

  @override
  Widget build(BuildContext context) {
    // Ikut berubah setiap tanggal haid di kalender diperbarui
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: CycleDataStore.data,
      builder: (context, data, _) {
        final record = MenstrualCycleRecord.fromQuestionnaire(data);

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          children: [
            _buildSingleRowFertileNavyCard(
              record: record,
              fertileDates: _fertileWindow(record),
            ),
            const SizedBox(height: 20),
            Text(
              'Saran Promil',
              style: PromilIntercoursePalette.font(18, FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: CustomPaint(
                painter: const _SoftMotifPainter(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
                  child: Column(
                    children: [
                      for (int i = 0; i < _tips.length; i++)
                        _TipRow(
                          number: i + 1,
                          title: _tips[i].$1,
                          detail: _tips[i].$2,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSingleRowFertileNavyCard({
    required MenstrualCycleRecord record,
    required List<DateTime> fertileDates,
  }) {
    // Belum ada catatan haid
    final first = fertileDates.isEmpty ? _norm(DateTime.now()) : fertileDates.first;
    final last = fertileDates.isEmpty ? first : fertileDates.last;
    final monthTitle = first.month == last.month
        ? _fullMonths[first.month - 1]
        : '${_fullMonths[first.month - 1]} - ${_fullMonths[last.month - 1]}';
    const navy = PromilIntercoursePalette.navy;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 9),
            decoration: const BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Text(
              monthTitle,
              style: PromilIntercoursePalette.font(
                16,
                FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 34),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: 0.16),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: CustomPaint(
                painter: const _NavyMotifPainter(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (fertileDates.isEmpty)
                        Text(
                          'Catat tanggal haidmu di kalender dulu, ya.',
                          textAlign: TextAlign.center,
                          style: PromilIntercoursePalette.font(
                            13,
                            FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final count = fertileDates.isEmpty
                              ? 1
                              : fertileDates.length;
                          const gap = 6.0;
                          final totalGap = gap * (count - 1);
                          final itemWidth =
                              ((constraints.maxWidth - totalGap) / count).clamp(
                                36.0,
                                68.0,
                              );
                          final needsScroll =
                              (itemWidth * count + totalGap) > constraints.maxWidth;
      
                          final rowChildren = <Widget>[
                            for (int i = 0; i < fertileDates.length; i++) ...[
                              Builder(
                                builder: (context) {
                                  final date = fertileDates[i];
                                  final isPeak = _isPeak(date, record);
                                  final dayName = _dayShort[date.weekday - 1];
                                  final contentColor = isPeak ? Colors.white : navy;
      
                                  return Container(
                                    width: itemWidth,
                                    height: 68,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      color: isPeak
                                          ? PromilIntercoursePalette.peakPink
                                          : PromilIntercoursePalette.fertilePinkSoft,
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          dayName,
                                          style: PromilIntercoursePalette.font(
                                            10.5,
                                            FontWeight.w700,
                                            color: contentColor.withValues(
                                              alpha: 0.85,
                                            ),
                                            height: 1.1,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${date.day}',
                                          style: PromilIntercoursePalette.font(
                                            14,
                                            FontWeight.w800,
                                            color: contentColor,
                                            height: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              if (i < fertileDates.length - 1)
                                const SizedBox(width: gap),
                            ],
                          ];
      
                          if (needsScroll) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(children: rowChildren),
                            );
                          }
      
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: rowChildren,
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PromilLegendVerticalOval(
                            color: PromilIntercoursePalette.fertilePinkSoft,
                            label: 'Masa subur',
                            textStyle: PromilIntercoursePalette.font(
                              11.5,
                              FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 18),
                          PromilLegendVerticalOval(
                            color: PromilIntercoursePalette.peakPink,
                            label: 'Puncak masa subur',
                            textStyle: PromilIntercoursePalette.font(
                              11.5,
                              FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TipRow extends StatelessWidget {
  final int number;
  final String title;
  final String detail;

  const _TipRow({
    required this.number,
    required this.title,
    required this.detail,
  });

  static const List<Shadow> _shadow = [
    Shadow(color: Color(0x66A8005E), blurRadius: 5),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$number.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                shadows: _shadow,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    shadows: _shadow,
                  ),
                ),
                const SizedBox(height: 2),
            Text(
                  detail,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                    color: Colors.white,
                    shadows: _shadow,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Latar pink dengan motif ulir dan kepingan salju yang samar
class _SoftMotifPainter extends CustomPainter {
  const _SoftMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFF66BD));

    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    var row = 0;
    for (var y = 50.0; y < size.height + 60; y += 140, row++) {
      final left = row.isEven;
      _spiral(
        canvas,
        Offset(left ? size.width - 45 : 40, y),
        56,
        left,
        swirl..strokeWidth = 9,
      );
    }

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    var i = 0;
    for (var y = 20.0; y < size.height; y += 85, i++) {
      final x = size.width * ((i * 0.37 + 0.55) % 1.0);
      _snowflake(canvas, Offset(x, y), i.isEven ? 8 : 5, snow);
    }
  }

  void _spiral(
    Canvas canvas,
    Offset c,
    double radius,
    bool clockwise,
    Paint paint,
  ) {
    final path = Path()..moveTo(c.dx, c.dy);
    for (var t = 0.02; t <= 1.0; t += 0.02) {
      final angle = t * math.pi * 3.5 * (clockwise ? 1 : -1);
      final r = radius * t;
      path.lineTo(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);
    }
    canvas.drawPath(path, paint);
  }

  void _snowflake(Canvas canvas, Offset c, double r, Paint paint) {
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      final d = Offset(math.cos(a) * r, math.sin(a) * r);
      canvas.drawLine(c - d, c + d, paint);
    }
  }

  @override
  bool shouldRepaint(_SoftMotifPainter oldDelegate) => false;
}
/// Motif samar untuk card navy (bulan dan tanggal)
class _NavyMotifPainter extends CustomPainter {
  const _NavyMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    _spiral(canvas, Offset(size.width - 38, 18), 44, true, swirl);
    _spiral(canvas, Offset(30, size.height - 16), 38, false, swirl);

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    const spots = [
      (0.10, 0.12, 6.0),
      (0.58, 0.07, 4.0),
      (0.93, 0.78, 6.0),
      (0.30, 0.90, 4.0),
    ];
    for (final (x, y, r) in spots) {
      final c = Offset(size.width * x, size.height * y);
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi / 3;
        final d = Offset(math.cos(a) * r, math.sin(a) * r);
        canvas.drawLine(c - d, c + d, snow);
      }
    }
  }

  void _spiral(
    Canvas canvas,
    Offset c,
    double radius,
    bool clockwise,
    Paint paint,
  ) {
    final path = Path()..moveTo(c.dx, c.dy);
    for (var t = 0.02; t <= 1.0; t += 0.02) {
      final angle = t * math.pi * 3.5 * (clockwise ? 1 : -1);
      final r = radius * t;
      path.lineTo(c.dx + math.cos(angle) * r, c.dy + math.sin(angle) * r);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_NavyMotifPainter oldDelegate) => false;
}