import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/menstruation/my_cycle/my_cycle_detail_screen.dart';

class CycleSummaryRecord {
  final int cycleNumber;
  final DateTime startDate;
  final DateTime endDate;
  final int cycleDurationDays;
  final int periodDurationDays;
  final int ovulationDayInCycle;
  final bool isCurrent;

  const CycleSummaryRecord({
    required this.cycleNumber,
    required this.startDate,
    required this.endDate,
    required this.cycleDurationDays,
    required this.periodDurationDays,
    required this.ovulationDayInCycle,
    this.isCurrent = false,
  });

  DateTime get ovulationDate =>
      startDate.add(Duration(days: math.max(0, ovulationDayInCycle - 1)));

  DateTime get fertileStartDate =>
      startDate.add(Duration(days: math.max(0, ovulationDayInCycle - 5)));

  DateTime get fertileEndDate =>
      startDate.add(Duration(days: math.max(0, ovulationDayInCycle)));

  DateTime get periodEndDate =>
      startDate.add(Duration(days: math.max(0, periodDurationDays - 1)));
}

class MyCycleDataHelper {
  static const Color primaryPurple = Color(0xFF4A073A);
  static const Color pinkAccent = Color(0xFFFEA7EC);
  static const Color creamAccent = Color(0xFFFFFFC2);

  static const List<String> shortMonthsId = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static DateTime normalizeDate(DateTime d) => DateTime(d.year, d.month, d.day);

  static String formatShortDate(DateTime d) {
    return '${shortMonthsId[d.month - 1]} ${d.day}';
  }

  static String formatDateRange(DateTime start, DateTime end) {
    if (start.year == end.year) {
      return '${formatShortDate(start)} - ${formatShortDate(end)}, ${end.year}';
    }
    return '${formatShortDate(start)}, ${start.year} - ${formatShortDate(end)}, ${end.year}';
  }

  static int parseCycleDays(dynamic rawCycle) {
    if (rawCycle is int && rawCycle > 0) return rawCycle;
    final text = rawCycle?.toString() ?? '';
    if (text.contains('21-28')) return 28;
    if (text.contains('21')) return 21;
    if (text.contains('35')) return 35;
    return 28;
  }

  static int parsePeriodDays(dynamic rawPeriod) {
    if (rawPeriod is int && rawPeriod > 0) return rawPeriod;
    final text = rawPeriod?.toString() ?? '';
    if (text.contains('1-2')) return 2;
    if (text.contains('3-5')) return 4;
    if (text.contains('6-7')) return 7;
    if (text.contains('7')) return 7;
    return 5;
  }

  static List<CycleSummaryRecord> buildRecentCycles(
    Map<String, dynamic>? data,
  ) {
    final now = normalizeDate(DateTime.now());
    final map = data ?? const <String, dynamic>{};

    final int defaultCycle = parseCycleDays(map['cycleLength']);
    final int defaultPeriod = parsePeriodDays(map['periodDuration']);
    final int defaultOvulationDay = (defaultCycle - 14).clamp(
      10,
      defaultCycle - 2,
    );

    final rawStarts = map['periodHistory'];
    if (rawStarts is List && rawStarts.isNotEmpty) {
      final dates = rawStarts.whereType<DateTime>().map(normalizeDate).toList()
        ..sort();

      if (dates.isNotEmpty) {
        final List<CycleSummaryRecord> all = [];
        for (int i = 0; i < dates.length; i++) {
          final start = dates[i];
          final bool isLast = i == dates.length - 1;
          final int duration = isLast
              ? math.max(1, now.difference(start).inDays + 1)
              : math.max(1, dates[i + 1].difference(start).inDays);
          final end = isLast
              ? start.add(Duration(days: math.max(defaultCycle, duration) - 1))
              : dates[i + 1].subtract(const Duration(days: 1));
          final int ovDay = (duration - 14).clamp(
            10,
            math.max(11, duration - 2),
          );

          all.add(
            CycleSummaryRecord(
              cycleNumber: i + 1,
              startDate: start,
              endDate: end,
              cycleDurationDays: duration,
              periodDurationDays: math.min(defaultPeriod, duration),
              ovulationDayInCycle: ovDay,
              isCurrent: isLast,
            ),
          );
        }

        final int startIndex = math.max(0, all.length - 6);
        return all.sublist(startIndex).reversed.toList();
      }
    }

    final DateTime lastPeriod = map['lastPeriodDate'] is DateTime
        ? normalizeDate(map['lastPeriodDate'] as DateTime)
        : now;

    final int elapsedDays = math.max(1, now.difference(lastPeriod).inDays + 1);
    final int plannedTotalDays = math.max(defaultCycle, elapsedDays);
    final DateTime estimatedEnd = lastPeriod.add(
      Duration(days: plannedTotalDays - 1),
    );

    return [
      CycleSummaryRecord(
        cycleNumber: 1,
        startDate: lastPeriod,
        endDate: estimatedEnd,
        cycleDurationDays: elapsedDays,
        periodDurationDays: math.min(defaultPeriod, plannedTotalDays),
        ovulationDayInCycle: defaultOvulationDay,
        isCurrent: true,
      ),
    ];
  }
}

class MyCycleHomeSection extends StatelessWidget {
  final Map<String, dynamic>? questionnaireData;

  const MyCycleHomeSection({super.key, this.questionnaireData});

  @override
  Widget build(BuildContext context) {
    final cycles = MyCycleDataHelper.buildRecentCycles(questionnaireData);
    final current = cycles.firstWhere(
      (c) => c.isCurrent,
      orElse: () => cycles.first,
    );
    final int totalDays = math.max(
      MyCycleDataHelper.parseCycleDays(questionnaireData?['cycleLength']),
      current.cycleDurationDays,
    );

    return _CycleJourneyCard(
      current: current,
      currentDay: current.cycleDurationDays.clamp(1, totalDays),
      totalDays: totalDays,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              MyCycleDetailScreen(questionnaireData: questionnaireData),
        ),
      ),
    );
  }
}

const Color _gold = Color(0xFFFFD45C);
const Color _deepPurple = Color(0xFF5B1580);

TextStyle _font(
  double size,
  FontWeight weight, [
  Color color = const Color(0xFF2D1038),
]) => GoogleFonts.plusJakartaSans(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.2,
);

class _CycleJourneyCard extends StatelessWidget {
  final CycleSummaryRecord current;
  final int currentDay;
  final int totalDays;
  final VoidCallback onTap;

  const _CycleJourneyCard({
    required this.current,
    required this.currentDay,
    required this.totalDays,
    required this.onTap,
  });

  String _dayMonth(DateTime d) =>
      '${d.day} ${MyCycleDataHelper.shortMonthsId[d.month - 1]}';

  DateTime _addDays(int days) {
    final s = current.startDate;
    return DateTime(s.year, s.month, s.day + days);
  }

  @override
  Widget build(BuildContext context) {
    // Dihitung dari panjang siklus penuh, bukan dari hari yang sudah lewat.
    final int ovDay = math.max(10, totalDays - 14);
    final DateTime fertileStart = _addDays(ovDay - 5);
    final DateTime fertileEnd = _addDays(ovDay);
    final String fertileText = fertileStart.month == fertileEnd.month
        ? '${fertileStart.day} – ${_dayMonth(fertileEnd)}'
        : '${_dayMonth(fertileStart)} – ${_dayMonth(fertileEnd)}';

    final bool inPeriod = currentDay <= current.periodDurationDays;
    final bool inFertile = currentDay > ovDay - 5 && currentDay <= ovDay + 1;
    final int remaining = math.max(0, totalDays - currentDay);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          color: Colors.white,
          border: Border.all(color: const Color(0xFFEDE4F2)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x145B1580),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Siklus Haid Saya', style: _font(18, FontWeight.w700)),
                const SizedBox(height: 8),
                _buildJourney(ovDay, inPeriod, inFertile, fertileText),
                const SizedBox(height: 16),
                Text.rich(
                  TextSpan(
                    text: 'Haid berikutnya ',
                    children: [
                      TextSpan(
                        text: remaining == 0
                            ? 'diperkirakan sekarang'
                            : '$remaining hari lagi',
                        style: const TextStyle(color: Color(0xFFC2185B)),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: _font(14, FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJourney(
    int ovDay,
    bool inPeriod,
    bool inFertile,
    String fertileText,
  ) {
    // Posisi di jalur: hari ovulasi = tengah jalur (bunga).
    final double t = currentDay <= ovDay
        ? 0.5 * (currentDay - 1) / math.max(1, ovDay - 1)
        : 0.5 + 0.5 * (currentDay - ovDay) / math.max(1, totalDays - ovDay);

    return SizedBox(
      height: 240,
      child: LayoutBuilder(
        builder: (context, box) {
          final double w = box.maxWidth;
          final double leftX = math.max(50, w * 0.13);
          final double rightX = w - leftX;
          final path = _buildPath(leftX, w / 2, rightX);
          final metric = path.computeMetrics().first;
          final Offset onPath = metric
              .getTangentForOffset(metric.length * t.clamp(0.18, 0.82))!
              .position;

          // Titik acuan balon "Kamu di sini".
          final Offset anchor = inPeriod
              ? Offset(leftX, 104)
              : inFertile
              ? Offset(w / 2, 44)
              : onPath.translate(0, -14);

          Widget label(double x, double top, String title, String sub) =>
              Positioned(
                left: x - 55,
                top: top,
                width: 110,
                child: Column(
                  children: [
                    Text(title, style: _font(13, FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text(sub, style: _font(12, FontWeight.w600)),
                  ],
                ),
              );

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _JourneyPainter(
                    leftX: leftX,
                    rightX: rightX,
                    marker: inPeriod || inFertile ? null : onPath,
                  ),
                ),
              ),
              label(w / 2, 130, 'Masa subur', fertileText),
              label(leftX, 200, 'Menstruasi', _dayMonth(current.startDate)),
              label(
                rightX,
                200,
                'Haid berikutnya',
                _dayMonth(_addDays(totalDays)),
              ),
              Positioned(
                left: anchor.dx - 60,
                top: anchor.dy - 36,
                width: 120,
                child: Column(
                  children: [
                    const _Pill(text: 'Kamu di sini'),
                    Transform.translate(
                      offset: const Offset(0, -9),
                      child: const Icon(
                        Icons.arrow_drop_down,
                        color: _deepPurple,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;

  const _Pill({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _deepPurple,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: _font(12, FontWeight.w800, Colors.white)),
    );
  }
}

Path _buildPath(double x1, double cx, double x2) {
  const double low = 158, high = 80;
  final double half = cx - x1;
  return Path()
    ..moveTo(x1, low)
    ..cubicTo(x1 + half * 0.75, low + 24, x1 + half * 0.45, high, cx, high)
    ..cubicTo(x2 - half * 0.45, high, x2 - half * 0.75, low + 24, x2, low);
}

class _JourneyPainter extends CustomPainter {
  final double leftX;
  final double rightX;
  final Offset? marker;

  const _JourneyPainter({
    required this.leftX,
    required this.rightX,
    this.marker,
  });

  // Warna jalur papan permainan (foto ke-2).
  static const List<Color> _trackColors = [
    Color(0xFF8B1FE0), // ungu
    Color(0xFFFF5FA8), // pink
    Color(0xFFFF8A1F), // oranye
    Color(0xFF6A4CF5), // ungu kebiruan
  ];

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final path = _buildPath(leftX, cx, rightX);

    // Tepi hijau lime seperti papan permainan.
    canvas.drawPath(path, _stroke(const Color(0xFFC6F032), 30));

    final metric = path.computeMetrics().first;
    const int count = 14;
    final double segment = metric.length / count;
    for (int i = 0; i < count; i++) {
      canvas.drawPath(
        metric.extractPath(i * segment, (i + 1) * segment),
        _stroke(_trackColors[i % _trackColors.length], 22)
          ..strokeCap = StrokeCap.butt,
      );
    }

    // Tanda "-" putih di setiap kotak.
    for (int i = 0; i < count; i++) {
      final tangent = metric.getTangentForOffset((i + 0.5) * segment)!;
      final Offset half = tangent.vector * 3.5;
      canvas.drawLine(
        tangent.position - half,
        tangent.position + half,
        _stroke(Colors.white, 2.5),
      );
    }

    if (marker != null) {
      canvas.drawCircle(marker!, 9, Paint()..color = Colors.white);
      canvas.drawCircle(marker!, 5, Paint()..color = const Color(0xFFC2185B));
    }

    _drawDrop(canvas, Offset(leftX, 150), 1.0, const [
      Color(0xFFFF6F91),
      Color(0xFFC91452),
    ]);
    _drawDrop(canvas, Offset(rightX, 154), 0.86, const [
      Color(0xFFD5C2FF),
      Color(0xFF7E57D6),
    ]);
    _drawFlower(canvas, Offset(cx, 80));
  }

  void _drawDrop(Canvas canvas, Offset c, double scale, List<Color> colors) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(scale);

    final drop = Path()
      ..moveTo(0, -44)
      ..cubicTo(8, -28, 34, -4, 34, 14)
      ..cubicTo(34, 33, 19, 44, 0, 44)
      ..cubicTo(-19, 44, -34, 33, -34, 14)
      ..cubicTo(-34, -4, -8, -28, 0, -44)
      ..close();

    canvas.drawPath(
      drop,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.4, -0.2),
          colors: colors,
        ).createShader(drop.getBounds()),
    );
    canvas.drawPath(drop, _stroke(Colors.white, 4));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-18, 10), width: 9, height: 16),
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  void _drawFlower(Canvas canvas, Offset c) {
    for (int i = 0; i < 6; i++) {
      final double angle = -math.pi / 2 + i * math.pi / 3;
      final petal = c + Offset(math.cos(angle), math.sin(angle)) * 21;
      final rect = Rect.fromCircle(center: petal, radius: 15);
      canvas.drawCircle(
        petal,
        15,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.3, -0.4),
            colors: [Color(0xFFFFF0A8), Color(0xFFFFB81F)],
          ).createShader(rect),
      );
    }
    canvas.drawCircle(c, 13, Paint()..color = _gold);

    final sparkle = Path()
      ..moveTo(c.dx, c.dy - 12)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + 12, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + 12)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - 12, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - 12);
    canvas.drawPath(sparkle, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_JourneyPainter old) =>
      old.leftX != leftX || old.rightX != rightX || old.marker != marker;
}