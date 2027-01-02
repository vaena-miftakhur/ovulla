import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class JadwalPromilCard extends StatelessWidget {
  final PromilScheduleData schedule;
  final VoidCallback onTap;
  final VoidCallback? onLhTestTap;
  final VoidCallback? onPeakFertileTap;
  final VoidCallback? onIntercourseTap;
  final VoidCallback? onHcgTestTap;

  const JadwalPromilCard({
    super.key,
    required this.schedule,
    required this.onTap,
    this.onLhTestTap,
    this.onPeakFertileTap,
    this.onIntercourseTap,
    this.onHcgTestTap,
  });

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _mutedSlate = Color(0xFF475569);

  static const List<String> _months = [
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

  String _fmtShort(DateTime date) => '${date.day} ${_months[date.month - 1]}';

  String _formatDateRange(DateTime start, DateTime end) {
    final s = _fmtShort(start);
    final e = _fmtShort(end);
    return start == end ? s : '$s – $e';
  }

  static DateTime _addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  /// Masa subur yang sedang berjalan atau berikutnya, aturannya sama persis
  /// dengan tanda masa subur di kalender.
  List<DateTime> _fertileWindow(MenstrualCycleRecord record) {
    var day = MenstrualCycleRecord.normalizeDate(DateTime.now());
    for (var i = 0; i < record.cycleLength * 2; i++) {
      if (record.isFertileDate(day)) break;
      day = _addDays(day, 1);
    }
    if (!record.isFertileDate(day)) return const [];

    while (record.isFertileDate(_addDays(day, -1))) {
      day = _addDays(day, -1);
    }
    final dates = <DateTime>[];
    while (record.isFertileDate(day) && dates.length < 10) {
      dates.add(day);
      day = _addDays(day, 1);
    }
    return dates;
  }

  /// Puncak: hari perkiraan ovulasi dan satu hari sebelumnya.
  bool _isPeak(DateTime date, MenstrualCycleRecord record) {
    final length = record.cycleLength;
    final ovulationOffset = (length - 14).clamp(10, length - 2) - 1;
    final diff = date.difference(record.lastPeriodDate).inDays;
    if (diff < 0) return false;
    final offset = diff % length;
    return offset == ovulationOffset || offset == ovulationOffset - 1;
  }

  /// Haid berikutnya menurut kalender: saat yang tepat untuk tes kehamilan.
  DateTime? _nextPeriodAfter(DateTime date, MenstrualCycleRecord record) {
    for (var i = 1; i <= record.cycleLength; i++) {
      final day = _addDays(date, i);
      if (record.isPredictedPeriodDate(day)) return day;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Ikut berubah setiap tanggal haid di kalender diperbarui
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: CycleDataStore.data,
      builder: (context, data, _) =>
          _buildCard(MenstrualCycleRecord.fromQuestionnaire(data)),
    );
  }

  Widget _buildCard(MenstrualCycleRecord record) {
    final fertile = _fertileWindow(record);
    final peak = fertile.where((d) => _isPeak(d, record)).toList();
    final hcgDate = fertile.isEmpty
        ? null
        : _nextPeriodAfter(fertile.last, record);

    final intercourseRange = fertile.isEmpty
        ? '-'
        : _formatDateRange(fertile.first, fertile.last);
    final lhText = fertile.isEmpty ? '-' : _fmtShort(fertile.first);
    final hcgText = hcgDate == null ? '-' : _fmtShort(hcgDate);
    final note = fertile.isEmpty
        ? 'Catat tanggal haidmu di kalender dulu supaya perkiraan masa subur '
              'bisa ditampilkan.'
        : 'Catatan perkiraan masa subur '
              '(${peak.isEmpty ? intercourseRange : _formatDateRange(peak.first, peak.last)}): '
              'waktu terbaik untuk berdua, idealnya tiap 1–2 hari. '
              'Cek dengan tes LH supaya perkiraannya lebih tepat.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9ECF5), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Jadwal Promil" (size 18) + Arrow '>' warna navy
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: Text(
                    'Jadwal Promil',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _navy,
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(999),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 24,
                    color: _navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Timeline 3 Buletan 3D (Masa subur -> Tes ovulasi (LH) -> Tes kehamilan (hCG))
          LayoutBuilder(
            builder: (context, constraints) {
              const orbSize = 70.0;
              final lineInset = orbSize / 2;
              return SizedBox(
                height: orbSize + 6,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: lineInset,
                      right: lineInset,
                      child: CustomPaint(
                        size: Size(constraints.maxWidth - orbSize, 4),
                        painter: const _DashedConnectorPainter(color: _pink),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _StepOrb3D(
                          size: orbSize,
                          orbColors: const [
                            Color(0xFFFF9AD5),
                            _pink,
                            Color(0xFFC2187A),
                          ],
                          highlightColor: const Color(0xFFFFD6EE),
                          iconBuilder: () => const Icon(
                            Icons.favorite_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                          onTap: onIntercourseTap ?? onPeakFertileTap ?? onTap,
                        ),
                        _StepOrb3D(
                          size: orbSize,
                          orbColors: const [
                            Color(0xFFFFE599),
                            Color(0xFFF5B942),
                            Color(0xFFD48814),
                          ],
                          highlightColor: const Color(0xFFFFF7D6),
                          iconBuilder: () => const CustomPaint(
                            size: Size(28, 38),
                            painter: _TestPackIconPainter(isCross: false),
                          ),
                          onTap: onLhTestTap ?? onTap,
                        ),
                        _StepOrb3D(
                          size: orbSize,
                          orbColors: const [
                            Color(0xFF9DF0DF),
                            Color(0xFF33BFA3),
                            Color(0xFF138672),
                          ],
                          highlightColor: const Color(0xFFDDFBF4),
                          iconBuilder: () => const CustomPaint(
                            size: Size(38, 28),
                            painter: _TestPackIconPainter(isCross: true),
                          ),
                          onTap: onHcgTestTap ?? onPeakFertileTap ?? onTap,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),

          // Caption per Buletan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _StepCaption(
                  title: 'Masa subur',
                  date: intercourseRange,
                  onTap: onIntercourseTap ?? onPeakFertileTap ?? onTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StepCaption(
                  title: 'Tes ovulasi\n(LH)',
                  date: lhText,
                  onTap: onLhTestTap ?? onTap,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _StepCaption(
                  title: 'Tes kehamilan\n(hCG)',
                  date: hcgText,
                  onTap: onHcgTestTap ?? onPeakFertileTap ?? onTap,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFECEFF6)),
          const SizedBox(height: 12),

          // Catatan Perkiraan Masa Subur (warna navy, satu paragraf tanpa bold/tanggal terpisah)
          GestureDetector(
            onTap: onPeakFertileTap ?? onTap,
            behavior: HitTestBehavior.opaque,
            // Navy dengan motif tipis
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: _navy),
                child: CustomPaint(
                  painter: const _NoteMotifPainter(),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    child: Text(
                      note,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        height: 1.42,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Motif ulir dan kepingan salju samar untuk card catatan
class _NoteMotifPainter extends CustomPainter {
  const _NoteMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    for (final c in [
      Offset(size.width - 26, 14),
      Offset(30, size.height - 6),
    ]) {
      final path = Path()..moveTo(c.dx, c.dy);
      for (var t = 0.02; t <= 1.0; t += 0.02) {
        final offset = Offset.fromDirection(t * 3.5 * 3.14159, 34 * t);
        path.lineTo(c.dx + offset.dx, c.dy + offset.dy);
      }
      canvas.drawPath(path, swirl);
    }

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    for (final p in const [
      Offset(0.08, 0.18),
      Offset(0.42, 0.86),
      Offset(0.66, 0.12),
      Offset(0.94, 0.74),
    ]) {
      final c = Offset(size.width * p.dx, size.height * p.dy);
      for (var k = 0; k < 3; k++) {
        final d = Offset.fromDirection(k * 3.14159 / 3, 4);
        canvas.drawLine(c - d, c + d, snow);
      }
    }
  }

  @override
  bool shouldRepaint(_NoteMotifPainter oldDelegate) => false;
}

class _StepOrb3D extends StatelessWidget {
  final double size;
  final List<Color> orbColors;
  final Color highlightColor;
  final Widget Function() iconBuilder;
  final VoidCallback onTap;

  const _StepOrb3D({
    required this.size,
    required this.orbColors,
    required this.highlightColor,
    required this.iconBuilder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.35, -0.38),
                  radius: 0.95,
                  colors: orbColors,
                  stops: const [0.0, 0.58, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: orbColors.last.withValues(alpha: 0.34),
                    blurRadius: 12,
                    offset: const Offset(0, 7),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.65),
                    blurRadius: 4,
                    offset: const Offset(-2, -2),
                    spreadRadius: -2,
                  ),
                ],
              ),
            ),
            Positioned(
              top: size * 0.1,
              left: size * 0.16,
              child: IgnorePointer(
                child: Container(
                  width: size * 0.34,
                  height: size * 0.19,
                  transform: Matrix4.rotationZ(-0.45),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        highlightColor.withValues(alpha: 0.72),
                        highlightColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(child: iconBuilder()),
          ],
        ),
      ),
    );
  }
}

/// Outline test pack:
/// - `isCross == false`: test pack vertikal dengan jendela hasil & garis kontrol/LH (ovulasi)
/// - `isCross == true`: test pack horizontal dengan jendela hasil & tanda '+' (kehamilan)
class _TestPackIconPainter extends CustomPainter {
  final bool isCross;

  const _TestPackIconPainter({required this.isCross});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.08,
        size.width * 0.72,
        size.height * 0.84,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(bodyRect, strokePaint);

    if (!isCross) {
      // Jendela baca / hasil di bagian atas-tengah
      final windowRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.31,
          size.height * 0.22,
          size.width * 0.38,
          size.height * 0.32,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(windowRect, strokePaint);

      // Garis hasil LH
      canvas.drawLine(
        Offset(size.width * 0.41, size.height * 0.38),
        Offset(size.width * 0.59, size.height * 0.38),
        strokePaint,
      );

      // Garis batas gagang celup di bawah
      canvas.drawLine(
        Offset(size.width * 0.22, size.height * 0.68),
        Offset(size.width * 0.78, size.height * 0.68),
        strokePaint,
      );
    } else {
      // Jendela hasil di sisi kiri-tengah
      final windowRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.24,
          size.height * 0.29,
          size.width * 0.32,
          size.height * 0.42,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(windowRect, strokePaint);

      // Tanda '+' hasil tes kehamilan
      final cx = size.width * 0.40;
      final cy = size.height * 0.50;
      canvas.drawLine(
        Offset(cx - size.width * 0.07, cy),
        Offset(cx + size.width * 0.07, cy),
        strokePaint,
      );
      canvas.drawLine(
        Offset(cx, cy - size.height * 0.09),
        Offset(cx, cy + size.height * 0.09),
        strokePaint,
      );

      // Garis batas tutup/gagang di kanan
      canvas.drawLine(
        Offset(size.width * 0.68, size.height * 0.16),
        Offset(size.width * 0.68, size.height * 0.84),
        strokePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TestPackIconPainter oldDelegate) =>
      oldDelegate.isCross != isCross;
}

class _StepCaption extends StatelessWidget {
  final String title;
  final String date;
  final VoidCallback onTap;

  const _StepCaption({
    required this.title,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF011837),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            date,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFD36AB),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedConnectorPainter extends CustomPainter {
  final Color color;

  const _DashedConnectorPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashSpace = 5.0;
    var x = 0.0;
    final y = size.height / 2;

    while (x < size.width) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dashWidth).clamp(0, size.width), y),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedConnectorPainter oldDelegate) =>
      oldDelegate.color != color;
}