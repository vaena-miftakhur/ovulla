import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/contraception/waktu_pencegahan/model/waktu_pencegahan_models.dart';

class WaktuPencegahanBerhubunganTab extends StatelessWidget {
  final WaktuPencegahanSchedule schedule;

  const WaktuPencegahanBerhubunganTab({super.key, required this.schedule});

  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _slateText = Color(0xFF475B77);
  static const Color _pinkAccent = Color(0xFFE85D9A);
  static const Color _pinkSoft = Color(0xFFFFA3C6);
  static const Color _pinkLight = Color(0xFFFFD6E7);

  static const List<String> _dayNames = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _monthNames = [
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

  static const List<String> _fullMonthNames = [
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

  TextStyle _font(
    double size,
    FontWeight weight, {
    Color color = _navy,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _monthTitle() {
    if (schedule.highRiskDates.isEmpty) return 'Masa subur';
    final sorted = [
      for (final d in schedule.highRiskDates) DateTime(d.year, d.month, d.day),
    ]..sort();
    final first = sorted.first;
    final last = sorted.last;
    final a = _fullMonthNames[first.month - 1];
    final b = _fullMonthNames[last.month - 1];
    if (first.year != last.year) return '$a ${first.year} – $b ${last.year}';
    return first.month == last.month
        ? '$a ${first.year}'
        : '$a – $b ${first.year}';
  }

  List<_PuzzleDayItem> _buildPuzzleDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (schedule.highRiskDates.isNotEmpty) {
      return schedule.highRiskDates.map((date) {
        final normalized = DateTime(date.year, date.month, date.day);
        return _PuzzleDayItem(
          topLabel: _dayNames[normalized.weekday - 1],
          mainLabel: '${normalized.day}',
          bottomLabel: _monthNames[normalized.month - 1],
          isActive: _isSameDay(normalized, today),
        );
      }).toList();
    }

    return [
      _PuzzleDayItem(
        topLabel: 'Masa Subur',
        mainLabel: schedule.highRiskRangeText,
        bottomLabel: '',
        isActive: true,
      ),
    ];
  }

  String _puzzleMeaningText() {
    final highRiskPhase = schedule.phases
        .where((p) => p.isHighRisk)
        .firstOrNull;
    final rangeText = schedule.highRiskRangeText.isNotEmpty
        ? schedule.highRiskRangeText
        : 'periode subur';

    if (highRiskPhase != null) {
      return 'Tanggal $rangeText pada potongan puzzle di atas merupakan hari pencegahan utama (${highRiskPhase.tag.toLowerCase()}). ${highRiskPhase.explanation}';
    }

    return 'Tanggal $rangeText merupakan perkiraan jendela subur berdasarkan siklus ${schedule.cycleLength} hari dari kuesioner. Tunda berhubungan tanpa proteksi atau gunakan pengaman secara konsisten.';
  }

  @override
  Widget build(BuildContext context) {
    final puzzleDays = _buildPuzzleDays();
    final upcomingPhases = schedule.phases.where((p) => !p.isHighRisk).toList();
    final displayPhases = upcomingPhases.isNotEmpty
        ? upcomingPhases
        : schedule.phases;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      physics: const BouncingScrollPhysics(),
      children: [
        // 1. Header hari pencegahan + card navy puzzle dengan badge bulan di atas
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Hari pencegahan',
              style: _font(16.5, FontWeight.w800, color: _navy),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _navy.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Siklus ${schedule.cycleLength} hari',
                style: _font(11, FontWeight.w700, color: _navy),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Stack(
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 18),
              padding: const EdgeInsets.fromLTRB(12, 28, 12, 14),
              decoration: BoxDecoration(
                color: _navy,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  _PuzzleBoard(items: puzzleDays, fontBuilder: _font),
                  if (schedule.highRiskDates.isNotEmpty &&
                      puzzleDays.any((d) => d.isActive)) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Potongan warna gelap = hari ini',
                      textAlign: TextAlign.center,
                      style: _font(10.5, FontWeight.w600, color: _pinkSoft),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _pinkAccent, width: 2.5),
              ),
              child: Text(
                _monthTitle(),
                style: _font(14.5, FontWeight.w800, color: _pinkAccent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 2. Penjelasan arti tanggal puzzle
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE6F2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: _pinkAccent,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _puzzleMeaningText(),
                  style: _font(
                    12.5,
                    FontWeight.w600,
                    color: _slateText,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 3. Fase selanjutnya bergaya poster kalender seperti foto 1
        Text(
          'Fase selanjutnya',
          style: _font(16.5, FontWeight.w800, color: _navy),
        ),
        const SizedBox(height: 12),
        if (displayPhases.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD6DCE5)),
            ),
            child: Text(
              'Belum ada fase lanjutan yang tercatat.',
              style: _font(12.5, FontWeight.w500, color: _slateText),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < displayPhases.length; i++) ...[
                _UpcomingPhaseBanner(
                  phase: displayPhases[i],
                  cardColor: const [
                    _pinkLight,
                    _pinkSoft,
                    Color(0xFFE8F1FF),
                    Color(0xFFF3E8FF),
                  ][i % 4],
                  pillColor: const [
                    Color(0xFFFFF3B0),
                    _pinkLight,
                    Color(0xFFDDF4E4),
                    Color(0xFFE7DCFF),
                  ][i % 4],
                  fontBuilder: _font,
                ),
                if (i != displayPhases.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
      ],
    );
  }
}

class _PuzzleDayItem {
  final String topLabel;
  final String mainLabel;
  final String bottomLabel;
  final bool isActive;

  const _PuzzleDayItem({
    required this.topLabel,
    required this.mainLabel,
    required this.bottomLabel,
    required this.isActive,
  });
}

/// Papan puzzle: semua potongan saling mengunci dan selalu muat selebar layar.
class _PuzzleBoard extends StatelessWidget {
  final List<_PuzzleDayItem> items;
  final TextStyle Function(double, FontWeight, {Color color, double? height})
  fontBuilder;

  const _PuzzleBoard({required this.items, required this.fontBuilder});

  static const int _maxPerRow = 7;
  static const double _cellHeight = 58;
  static const double _maxCellWidth = 54;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (items.length / _maxPerRow).ceil();
        final columns = (items.length / rows).ceil();
        final cellWidth = items.length == 1
            ? constraints.maxWidth
            : math.min(constraints.maxWidth / columns, _maxCellWidth);
        final knob = math.min(cellWidth, _cellHeight);
        final depth = knob * 0.25;

        return Center(
          child: SizedBox(
            width: cellWidth * columns,
            height: _cellHeight * rows,
            child: CustomPaint(
              painter: _PuzzlePainter(
                colors: [
                  for (final item in items)
                    item.isActive
                        ? const Color(0xFF1E3A66)
                        : WaktuPencegahanBerhubunganTab._pinkAccent,
                ],
                columns: columns,
                cellSize: Size(cellWidth, _cellHeight),
                knob: knob,
              ),
              child: Stack(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Positioned(
                      left: (i % columns) * cellWidth,
                      top: (i ~/ columns) * _cellHeight,
                      width: cellWidth,
                      height: _cellHeight,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          i % columns > 0 ? depth * 0.8 : 3,
                          i >= columns ? depth * 0.6 : 3,
                          3,
                          3,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _label(items[i]),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(_PuzzleDayItem item) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.topLabel,
          style: fontBuilder(9, FontWeight.w700, color: Colors.white),
        ),
        Text(
          item.mainLabel,
          style: fontBuilder(14, FontWeight.w800, color: Colors.white),
        ),
        if (item.bottomLabel.isNotEmpty)
          Text(
            item.bottomLabel,
            style: fontBuilder(9, FontWeight.w700, color: Colors.white),
          ),
      ],
    );
  }
}

class _PuzzlePainter extends CustomPainter {
  final List<Color> colors;
  final int columns;
  final Size cellSize;
  final double knob;

  const _PuzzlePainter({
    required this.colors,
    required this.columns,
    required this.cellSize,
    required this.knob,
  });

  void _edge(Path path, Offset a, Offset b, int type) {
    if (type == 0) {
      path.lineTo(b.dx, b.dy);
      return;
    }

    final dir = (b - a) / (b - a).distance;
    final normal = Offset(dir.dy, -dir.dx) * type.toDouble();
    final mid = (a + b) / 2;
    Offset p(double u, double v) =>
        mid + dir * (u * knob) + normal * (v * knob);

    void curve(Offset c1, Offset c2, Offset end) =>
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);

    final start = p(-0.12, 0);
    path.lineTo(start.dx, start.dy);
    curve(p(-0.06, 0), p(-0.06, 0.05), p(-0.08, 0.09));
    curve(p(-0.19, 0.18), p(-0.10, 0.25), p(0, 0.25));
    curve(p(0.10, 0.25), p(0.19, 0.18), p(0.08, 0.09));
    curve(p(0.06, 0.05), p(0.06, 0), p(0.12, 0));
    path.lineTo(b.dx, b.dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final count = colors.length;

    for (var i = 0; i < count; i++) {
      final col = i % columns;
      final row = i ~/ columns;
      final rect =
          Offset(col * cellSize.width, row * cellSize.height) & cellSize;

      final hasRight = col < columns - 1 && i + 1 < count;
      final hasBelow = i + columns < count;

      final path = Path()..moveTo(rect.left, rect.top);
      _edge(path, rect.topLeft, rect.topRight, row > 0 ? -1 : 0);
      _edge(path, rect.topRight, rect.bottomRight, hasRight ? 1 : 0);
      _edge(path, rect.bottomRight, rect.bottomLeft, hasBelow ? 1 : 0);
      _edge(path, rect.bottomLeft, rect.topLeft, col > 0 ? -1 : 0);
      path.close();

      canvas.drawPath(path, Paint()..color = colors[i]);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PuzzlePainter oldDelegate) =>
      !listEquals(colors, oldDelegate.colors) ||
      columns != oldDelegate.columns ||
      cellSize != oldDelegate.cellSize ||
      knob != oldDelegate.knob;
}

class _UpcomingPhaseBanner extends StatelessWidget {
  final IntercoursePhaseGuide phase;
  final Color cardColor;
  final Color pillColor;
  final TextStyle Function(double, FontWeight, {Color color, double? height})
  fontBuilder;

  const _UpcomingPhaseBanner({
    required this.phase,
    required this.cardColor,
    required this.pillColor,
    required this.fontBuilder,
  });

  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _pinkAccent = Color(0xFFD62976);
  static const Color _lightGreyBorder = Color(0xFFD6DCE5);

  String _cleanDateLabel(String raw) {
    return raw
        .replaceAll(RegExp(r'\(\s*haid\s*\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\bhaid\b', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _cleanPhaseTag(String raw) {
    return raw
        .replaceAll(RegExp(r'\(\s*haid\s*\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  (String month, String days) _splitRange(String raw) {
    final cleaned = _cleanDateLabel(raw);
    final normalized = cleaned.replaceAll('–', '-').trim();
    final monthMatch = RegExp(
      r'(Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agt|Agu|Sep|Okt|Nov|Des)[a-z]*',
      caseSensitive: false,
    ).firstMatch(normalized);
    final month = monthMatch?.group(0) ?? '';
    final days = normalized
        .replaceAll(RegExp(r'\b20\d{2}\b'), '')
        .replaceAll(
          RegExp(
            r'(Jan|Feb|Mar|Apr|Mei|Jun|Jul|Agt|Agu|Sep|Okt|Nov|Des)[a-z]*',
            caseSensitive: false,
          ),
          '',
        )
        .trim()
        .replaceAll(RegExp(r'^[-–,\s]+|[-–,\s]+$'), '');
    return (month.isEmpty ? 'TGL' : month, days.isEmpty ? normalized : days);
  }

  @override
  Widget build(BuildContext context) {
    final (monthText, dayText) = _splitRange(phase.dateRangeLabel);
    final tagText = _cleanPhaseTag(phase.tag);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B1E3B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Mini kalender dengan label bulan di atasnya (outline abu muda)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _lightGreyBorder, width: 1.2),
                ),
                child: Text(
                  monthText,
                  style: fontBuilder(10, FontWeight.w800, color: _navy),
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 72,
                padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _lightGreyBorder, width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F0B1E3B),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var r = 0; r < 4; r++)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _lightGreyBorder,
                                width: 1.2,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        dayText,
                        maxLines: 1,
                        style: fontBuilder(
                          17,
                          FontWeight.w900,
                          color: _navy,
                          height: 1.05,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Nama fase kecil + anjuran pengaman tampil penuh tanpa terpotong
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tagText.toUpperCase(),
                  style: fontBuilder(10.5, FontWeight.w800, color: _pinkAccent),
                ),
                const SizedBox(height: 3),
                Text(
                  phase.actionText,
                  softWrap: true,
                  style: fontBuilder(
                    14.5,
                    FontWeight.w900,
                    color: _navy,
                    height: 1.22,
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
