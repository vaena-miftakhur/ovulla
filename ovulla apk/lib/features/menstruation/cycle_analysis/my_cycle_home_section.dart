// lib/features/menstruation/cycle_analysis/cycle_history_analysis_invite_card.dart
//
// Shortcut card di Home. Perhitungan siklus & deteksi gangguan kini diambil
// dari CycleAnalysisEngine (lib/features/menstruation/cycle_analysis/cycle_analysis_engine.dart)
// supaya angkanya selalu sama persis dengan yang ditampilkan di halaman
// CycleHistoryAnalysisScreen (detail analisis).

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/cycle_analysis_engine.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/detail_cycle_analysis.dart';

class CycleHistoryAnalysisInviteCard extends StatelessWidget {
  final Map<String, dynamic>? questionnaireData;

  const CycleHistoryAnalysisInviteCard({super.key, this.questionnaireData});

  static const Color _cardWhite = Color(0xFFFFFFFF);
  static const Color _textBlack = Color(0xFF111111);
  static const Color _textGrey = Color(0xFF6B7280);
  static const Color _dividerColor = Color(0xFFEDF1F7);
  static const Color _brandPink = Color(0xFFFD36AB);
  // Bar bulan lalu: pink muda ke putih. Bar bulan berjalan: lebih pekat.
  static const List<Color> _barSoft = [Color(0xFFFF8FCF), Color(0xFFFFE8F5)];
  static const List<Color> _barActive = [_brandPink, Color(0xFFFFC4E5)];
  static const Color _badgeGreenBg = Color(0xFFE3F5EC);
  static const Color _badgeGreenText = Color(0xFF1E7E5A);
  static const Color _badgeAmberBg = Color(0xFFFEF3C7);
  static const Color _badgeAmberText = Color(0xFFB45309);

  static const int _monthSlots = 6;
  static const double _maxBarWidth = 32;

  @override
  Widget build(BuildContext context) {
    final result = CycleAnalysisEngine.analyze(questionnaireData);
    // Card hanya menampilkan 6 bulan terakhir.
    final bars = result.bars.length > _monthSlots
        ? result.bars.sublist(result.bars.length - _monthSlots)
        : result.bars;
    final bool hasEnoughData = result.hasEnoughData;
    final int avgCycleDays = result.averageDays ?? 28;
    final bool isRegular = result.isRegularOverall;
    final disruptions = result.disruptions;

    final int maxBarValue = bars.fold<int>(
      28,
      (prev, item) => math.max(prev, item.value),
    );

    final String indicationHeadline = !hasEnoughData
        ? '-'
        : (disruptions.isEmpty
              ? 'Normal'
              : disruptions.map((d) => d.label).join(', '));
    final String indicationSubtitle = !hasEnoughData
        ? 'Data belum cukup'
        : (disruptions.isEmpty
              ? 'Tidak ada indikasi gangguan'
              : disruptions.map((d) => d.reason).join(' • '));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CycleHistoryAnalysisScreen(
                questionnaireData: questionnaireData,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _cardWhite,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _dividerColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: _textBlack.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analisis Siklus Saya',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 108,
                child: bars.isEmpty
                    ? Center(
                        child: Text(
                          'Data belum cukup',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: _textGrey,
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          // Lebar card dibagi 6, jadi jarak antar bar selalu sama.
                          final slotWidth = constraints.maxWidth / _monthSlots;
                          final barWidth =
                              math.min(_maxBarWidth, slotWidth * 0.65);

                          return Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: List.generate(bars.length, (index) {
                              final bar = bars[index];
                              final double heightRatio =
                                  (bar.value / math.max(1, maxBarValue))
                                      .clamp(0.24, 1.0);

                              return SizedBox(
                                width: slotWidth,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CycleBarDetailScreen(
                                        bar: bar,
                                        periodDays:
                                            result.periodDurationDays ?? 5,
                                        averageDays: avgCycleDays,
                                        isDemo: result.isDemo,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${bar.value}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: bar.isLatest
                                              ? _brandPink
                                              : _textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: FractionallySizedBox(
                                            heightFactor: heightRatio,
                                            widthFactor: 1,
                                            child: Center(
                                              child: Container(
                                                width: barWidth,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors:
                                                        bar.isLatest ? _barActive : _barSoft,
                                                  ),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        bar.monthLabel,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: bar.isLatest
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: _textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 14),
              const Divider(height: 1, color: _dividerColor),
              const SizedBox(height: 14),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rata-rata siklus',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: _textGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasEnoughData ? '$avgCycleDays hari' : '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: _textBlack,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (!hasEnoughData)
                          Text(
                            'Data belum cukup',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _textGrey,
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isRegular ? _badgeGreenBg : _badgeAmberBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isRegular ? 'Teratur' : 'Kurang teratur',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isRegular
                                    ? _badgeGreenText
                                    : _badgeAmberText,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  Container(
                    width: 1,
                    height: 76,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    color: _dividerColor,
                  ),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gangguan menstruasi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: _textGrey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          indicationHeadline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: disruptions.isEmpty ? 22 : 15.5,
                            fontWeight: FontWeight.w800,
                            color: disruptions.isEmpty
                                ? _textBlack
                                : _badgeAmberText,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          indicationSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: _textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Halaman detail satu siklus (dibuka saat bar di-tap)
// ---------------------------------------------------------------------------

class CycleBarDetailScreen extends StatelessWidget {
  final CycleBarPoint bar;
  final int periodDays;
  final int averageDays;
  final bool isDemo;

  const CycleBarDetailScreen({
    super.key,
    required this.bar,
    required this.periodDays,
    required this.averageDays,
    this.isDemo = false,
  });

  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _grey = Color(0xFF6B7280);
  static const Color _bg = Color(0xFFFFF7FB);
  static const Color _periodColor = Color(0xFFE5396F);
  static const Color _fertileColor = Color(0xFF4A8BE0);
  static const Color _ovulationColor = Color(0xFF1F9C76);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static String _fmt(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  static TextStyle _style(double size, FontWeight weight, Color color) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.35,
      );

  @override
  Widget build(BuildContext context) {
    final start = bar.startDate;
    DateTime day(int n) => DateTime(start.year, start.month, start.day + n - 1);

    // Siklus yang masih berjalan belum punya panjang final,
    // jadi perhitungannya memakai rata-rata siklus.
    final bool running = bar.nextDate == null;
    final int length = math.max(21, running ? averageDays : bar.value);

    // Aturan sama dengan kalender: ovulasi = panjang siklus - 14,
    // masa subur = 4 hari sebelum sampai 1 hari sesudah ovulasi.
    final int ovulationDay = (length - 14).clamp(10, length - 2).toInt();
    final int fertileStart = math.max(ovulationDay - 4, periodDays + 1);
    final int fertileEnd = ovulationDay + 1;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _navy),
        title: Text(
          'Siklus ${bar.monthLabel} ${start.year}',
          style: _style(17, FontWeight.w800, _navy),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _hero(running),
            const SizedBox(height: 16),
            _timeline(length, ovulationDay, fertileStart, fertileEnd),
            const SizedBox(height: 16),
            _PhaseTicket(
              phase: _Phase.period,
              title: 'Haid',
              value: '${_fmt(day(1))} - ${_fmt(day(periodDays))}',
              note: 'Total $periodDays hari',
            ),
            const SizedBox(height: 12),
            _PhaseTicket(
              phase: _Phase.fertile,
              title: 'Masa subur',
              value: '${_fmt(day(fertileStart))} - ${_fmt(day(fertileEnd))}',
              note: 'Total ${fertileEnd - fertileStart + 1} hari',
            ),
            const SizedBox(height: 12),
            _PhaseTicket(
              phase: _Phase.ovulation,
              title: 'Hari ovulasi',
              value: _fmt(day(ovulationDay)),
              note: 'Hari ke-$ovulationDay dari siklus',
            ),
            const SizedBox(height: 18),
            Text(
              'Masa subur dan ovulasi adalah perkiraan dari hitungan kalender.',
              textAlign: TextAlign.center,
              style: _style(11.5, FontWeight.w600, _grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _hero(bool running) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_pink, Color(0xFFFF8AC2)],
        ),
      ),
      child: Column(
        children: [
          Text(
            running ? 'Siklus berjalan' : 'Lama durasi siklus',
            style: _style(13, FontWeight.w700, Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            running ? 'Hari ke-${bar.value}' : '${bar.value} hari',
            style: _style(34, FontWeight.w800, Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            running
                ? 'Mulai ${_fmt(bar.startDate)}'
                : '${_fmt(bar.startDate)} sampai haid berikutnya ${_fmt(bar.nextDate!)}',
            textAlign: TextAlign.center,
            style: _style(12, FontWeight.w600, Colors.white),
          ),
          if (isDemo) ...[
            const SizedBox(height: 10),
            Text('DATA CONTOH', style: _style(11, FontWeight.w800, _navy)),
          ],
        ],
      ),
    );
  }

  /// Garis waktu satu siklus: haid, masa subur, dan ovulasi.
  Widget _timeline(int length, int ovulation, int fertileStart, int fertileEnd) {
    Color colorFor(int d) {
      if (d <= periodDays) return _periodColor;
      if (d == ovulation) return _ovulationColor;
      if (d >= fertileStart && d <= fertileEnd) return _fertileColor;
      return const Color(0xFFF3D9E8);
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (int d = 1; d <= length; d++)
                Expanded(
                  child: Container(
                    height: d == ovulation ? 26 : 18,
                    margin: const EdgeInsets.symmetric(horizontal: 0.7),
                    decoration: BoxDecoration(
                      color: colorFor(d),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Hari 1', style: _style(10.5, FontWeight.w600, _grey)),
              Text('Hari $length', style: _style(10.5, FontWeight.w600, _grey)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Card fase berbentuk tiket: gambar fase di kiri, keterangan di kanan
// ---------------------------------------------------------------------------

enum _Phase { period, fertile, ovulation }

const double _stubWidth = 96;

class _PhaseTicket extends StatelessWidget {
  final _Phase phase;
  final String title;
  final String value;
  final String note;

  const _PhaseTicket({
    required this.phase,
    required this.title,
    required this.value,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    TextStyle style(double size, FontWeight weight) =>
        GoogleFonts.plusJakartaSans(
          fontSize: size,
          fontWeight: weight,
          color: Colors.white,
          height: 1.35,
        );

    return CustomPaint(
      painter: _TicketPainter(phase),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112),
        child: Padding(
          // Kanan diberi ruang untuk motif supaya tidak menimpa teks
          padding: const EdgeInsets.fromLTRB(_stubWidth + 18, 20, 44, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toUpperCase(), style: style(12, FontWeight.w800)),
              const SizedBox(height: 4),
              Text(value, style: style(15, FontWeight.w800)),
              const SizedBox(height: 2),
              Text(note, style: style(11.5, FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketPainter extends CustomPainter {
  final _Phase phase;
  const _TicketPainter(this.phase);

  static const Color _ink = Color(0xFF4A2545);

  /// Gradasi tiap tiket: haid pink, masa subur biru, ovulasi hijau.
  List<Color> get _gradient => switch (phase) {
        _Phase.period => const [Color(0xFFE5396F), Color(0xFFFF85B8)],
        _Phase.fertile => const [Color(0xFF2F6BD0), Color(0xFF6CB0F2)],
        _Phase.ovulation => const [Color(0xFF158063), Color(0xFF52C296)],
      };

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, [double width = 1.6]) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bentuk tiket: sudut membulat dengan takik di garis sobek dan sisi luar
    var ticket = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(14)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: const Offset(_stubWidth, 0), radius: 9))
      ..addOval(Rect.fromCircle(center: Offset(_stubWidth, h), radius: 9))
      ..addOval(Rect.fromCircle(center: Offset(0, h / 2), radius: 9))
      ..addOval(Rect.fromCircle(center: Offset(w, h / 2), radius: 9));
    ticket = Path.combine(PathOperation.difference, ticket, notches);

    canvas.drawPath(
      ticket,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: _gradient,
        ).createShader(Offset.zero & size),
    );

    // Garis sobek putus-putus
    for (double y = 14; y < h - 14; y += 9) {
      canvas.drawLine(Offset(_stubWidth, y), Offset(_stubWidth, y + 4.5),
          _stroke(Colors.white.withValues(alpha: 0.85), 1.6));
    }

    canvas.save();
    canvas.clipPath(ticket);
    _motif(canvas, w, h);
    canvas.restore();

    final c = Offset(_stubWidth / 2 + 3, h / 2);
    switch (phase) {
      case _Phase.period:
        _drop(canvas, c);
      case _Phase.fertile:
        _egg(canvas, c);
      case _Phase.ovulation:
        _flower(canvas, c);
    }
  }

  /// Motif kecil di sisi kanan panel, beda untuk tiap fase.
  void _motif(Canvas canvas, double w, double h) {
    final white = Colors.white.withValues(alpha: 0.55);
    final right = w - 30;
    switch (phase) {
      case _Phase.period:
        _smallDrop(canvas, Offset(right, 26), 8, white);
        _smallDrop(canvas, Offset(right + 11, 48), 5, white);
        for (final dy in [0.0, 8.0]) {
          final wave = Path()..moveTo(w - 74, h - 22 + dy);
          for (int i = 0; i < 4; i++) {
            wave.relativeQuadraticBezierTo(8, -7, 16, 0);
          }
          canvas.drawPath(wave, _stroke(white, 2));
        }
      case _Phase.ovulation:
        for (final f in [
          (Offset(right + 2, 26), 5.0),
          (Offset(right + 8, h - 28), 6.5),
          (Offset(right - 20, h - 14), 3.5),
        ]) {
          for (int i = 0; i < 5; i++) {
            final a = i * 2 * math.pi / 5;
            canvas.drawCircle(
                f.$1 + Offset(math.cos(a), math.sin(a)) * f.$2,
                f.$2 * 0.75,
                _fill(white));
          }
          canvas.drawCircle(f.$1, f.$2 * 0.6, _fill(const Color(0xFFFFD75E)));
        }
      case _Phase.fertile:
        for (final r in [16.0, 27.0, 38.0]) {
          canvas.drawCircle(Offset(w - 14, h - 8), r, _stroke(white, 1.6));
        }
        _sparkle(canvas, Offset(right + 2, 28), 8, Colors.white);
        _sparkle(canvas, Offset(right - 14, 18), 4, Colors.white);
    }
  }

  void _smallDrop(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r * 1.6)
      ..quadraticBezierTo(c.dx + r, c.dy - r * 0.4, c.dx + r, c.dy + r * 0.2)
      ..arcToPoint(Offset(c.dx - r, c.dy + r * 0.2),
          radius: Radius.circular(r))
      ..quadraticBezierTo(c.dx - r, c.dy - r * 0.4, c.dx, c.dy - r * 1.6)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  void _drop(Canvas canvas, Offset c) {
    final path = Path()
      ..moveTo(c.dx, c.dy - 31)
      ..cubicTo(c.dx + 8, c.dy - 18, c.dx + 22, c.dy - 5, c.dx + 22, c.dy + 8)
      ..arcToPoint(Offset(c.dx - 22, c.dy + 8),
          radius: const Radius.circular(22))
      ..cubicTo(c.dx - 22, c.dy - 5, c.dx - 8, c.dy - 18, c.dx, c.dy - 31)
      ..close();
    canvas.drawPath(path, _fill(const Color(0xFFFFE3EE)));
    canvas.drawPath(path, _stroke(_ink));
    canvas.drawOval(
        Rect.fromCenter(center: c + const Offset(-11, -1), width: 6, height: 11),
        _fill(const Color(0xFFFF9CC2)));
  }

  void _flower(Canvas canvas, Offset c) {
    for (int i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * math.pi / 3;
      final p = c + Offset(math.cos(a), math.sin(a)) * 18;
      canvas.drawCircle(p, 11.5, _fill(Colors.white));
      canvas.drawCircle(p, 11.5, _stroke(_ink));
    }
    canvas.drawCircle(c, 15, _fill(const Color(0xFFFFD75E)));
    canvas.drawCircle(c, 15, _stroke(_ink));
  }

  void _egg(Canvas canvas, Offset c) {
    // Butiran di sekeliling sel telur
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * 28, 3.4,
          _fill(const Color(0xFFFFB347)));
    }
    canvas.drawCircle(c, 22, _fill(const Color(0xFFFFD75E)));
    canvas.drawCircle(c, 22, _stroke(_ink));
    canvas.drawCircle(c + const Offset(-9, -10), 4,
        _fill(Colors.white.withValues(alpha: 0.85)));
  }

  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  @override
  bool shouldRepaint(covariant _TicketPainter oldDelegate) =>
      oldDelegate.phase != phase;
}