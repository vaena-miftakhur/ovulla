// lib/features/menstruation/cycle_analysis/cycle_history_analysis_screen.dart
//
// Halaman detail "Analisis Siklus Saya", terdiri dari 3 card:
//  1. Hero stats: siklus terpendek / rata-rata / terpanjang (lingkaran flat/2D)
//  2. Grafik tren 6 siklus terakhir (gradasi pink-putih di grafik, pink solid
//     di baris nama bulan)
//  3. Kesimpulan pola siklus (judul ditengah seperti bingkai banner, poin
//     bernomor 1-4, poin ke-4 = indikasi gangguan menstruasi + penyebab &
//     saran singkat)
//
// Data siklus diambil dari CycleAnalysisEngine, yang membaca questionnaireData
// (data ini juga yang diperbarui ulang oleh CalendarScreen lewat
// onCycleDataUpdated), sehingga datanya selalu sinkron dengan shortcut card
// di Home (CycleHistoryAnalysisInviteCard).
//
// Jika riwayat siklus pengguna belum mencapai >= 3 bulan, seluruh konten
// memakai data contoh dan diberi lapisan abu-abu transparan bertuliskan
// "Data Contoh" di setiap card, supaya pengguna tahu ini bukan datanya sendiri.

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/cycle_analysis_engine.dart';

class CycleHistoryAnalysisScreen extends StatelessWidget {
  final Map<String, dynamic>? questionnaireData;

  const CycleHistoryAnalysisScreen({super.key, this.questionnaireData});

  static const Color _bg = Color(0xFFF8F9FC);
  static const Color _titleBlack = Color(0xFF111111);

  @override
  Widget build(BuildContext context) {
    final result = CycleAnalysisEngine.analyze(questionnaireData);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _titleBlack),
        title: Text(
          'Detail Analisis Siklus',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _titleBlack,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.isDemo) ...[
                _DemoNotice(),
                const SizedBox(height: 14),
              ],
              _DemoWrap(
                isDemo: result.isDemo,
                child: _CycleStatsHeroCard(
                  shortest: result.shortestDays,
                  average: result.averageDays,
                  longest: result.longestDays,
                ),
              ),
              const SizedBox(height: 16),
              _DemoWrap(
                isDemo: result.isDemo,
                child: _CycleTrendChartCard(bars: result.bars),
              ),
              const SizedBox(height: 16),
              _DemoWrap(
                isDemo: result.isDemo,
                child: _CycleConclusionCard(result: result),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banner informasi non-overlay di atas, menjelaskan kenapa datanya contoh.
class _DemoNotice extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF2FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE3FB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF4942E4)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Riwayat siklusmu belum mencapai 6 bulan, jadi tampilan di bawah ini memakai data contoh supaya kamu bisa melihat gambaran analisisnya.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF3B3B3B),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Membungkus card dengan lapisan abu-abu transparan + label "Data Contoh"
/// ketika [isDemo] true.
class _DemoWrap extends StatelessWidget {
  final bool isDemo;
  final Widget child;

  const _DemoWrap({required this.isDemo, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!isDemo) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 0.6, sigmaY: 0.6),
                child: Container(
                  color: Colors.black.withValues(alpha: 0.16),
                  alignment: Alignment.center,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Text(
                      'DATA CONTOH',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: const Color(0xFF4942E4),
                      ),
                    ),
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

// ---------------------------------------------------------------------------
// CARD 1: Hero stats (terpendek / rata-rata / terpanjang) - lingkaran flat 2D
// ---------------------------------------------------------------------------

class _CycleStatsHeroCard extends StatelessWidget {
  final int? shortest;
  final int? average;
  final int? longest;

  const _CycleStatsHeroCard({
    required this.shortest,
    required this.average,
    required this.longest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias, // motif tidak keluar dari sudut card
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF5FA8), Color(0xFFFF8AC2)],
        ),
      ),
      child: CustomPaint(
        painter: const _HeroMotifPainter(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          child: Column(
            children: [
              Text(
                'Rata-rata Siklus Anda',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _StatCircle(
                    value: shortest,
                    label: 'terpendek',
                    size: 84,
                    background: const Color(0xFFC9BFF2),
                    textColor: Colors.white,
                  ),
                  _StatCircle(
                    value: average,
                    label: 'rata-rata',
                    size: 100,
                    background: const Color(0xFFF6C84C),
                    textColor: const Color(0xFF6B4A12),
                  ),
                  _StatCircle(
                    value: longest,
                    label: 'terpanjang',
                    size: 84,
                    background: Colors.white,
                    textColor: const Color(0xFFE8458E),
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

class _StatCircle extends StatelessWidget {
  final int? value;
  final String label;
  final double size;
  final Color background;
  final Color textColor;

  const _StatCircle({
    required this.value,
    required this.label,
    required this.size,
    required this.background,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        // Tinggi disamakan supaya ketiga label sejajar
        SizedBox(
          height: 100,
          child: Center(
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: background, // warna flat/solid (2D)
              ),
              child: Text(
                value != null ? '$value' : '-',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: size * 0.34,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
/// Motif tipis card rata-rata siklus: lingkaran garis, gelombang, dan kilau.
class _HeroMotifPainter extends CustomPainter {
  const _HeroMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    // Lingkaran berlapis di dua sudut
    for (final r in [26.0, 42.0, 58.0]) {
      canvas.drawCircle(Offset(w, 0), r, line);
      canvas.drawCircle(Offset(0, h), r, line);
    }

    // Gelombang halus
    for (final dy in [0.0, 12.0]) {
      final wave = Path()
        ..moveTo(0, h * 0.34 + dy)
        ..cubicTo(w * 0.28, h * 0.14 + dy, w * 0.62, h * 0.58 + dy,
            w, h * 0.36 + dy);
      canvas.drawPath(wave, line);
    }

    // Kilau kecil
    final spark = Paint()..color = Colors.white.withValues(alpha: 0.3);
    void sparkle(double x, double y, double r) {
      final p = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x, y, x + r, y)
        ..quadraticBezierTo(x, y, x, y + r)
        ..quadraticBezierTo(x, y, x - r, y)
        ..quadraticBezierTo(x, y, x, y - r)
        ..close();
      canvas.drawPath(p, spark);
    }

    sparkle(w * 0.08, h * 0.14, 7);
    sparkle(w * 0.19, h * 0.25, 4);
    sparkle(w * 0.90, h * 0.82, 7);
    sparkle(w * 0.80, h * 0.92, 4);
  }

  @override
  bool shouldRepaint(covariant _HeroMotifPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// CARD 2: Grafik tren 6 siklus terakhir
// ---------------------------------------------------------------------------

class _CycleTrendChartCard extends StatelessWidget {
  final List<CycleBarPoint> bars;

  const _CycleTrendChartCard({required this.bars});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Bagian grafik: gradasi pink -> putih
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFF5FA8), Color(0xFFFFA6CF)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tren 6 Siklus Terakhir',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF6B1640),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Titik kuning menandai siklus di luar rentang normal (21-35 hari).',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B1640),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: bars.isEmpty
                      ? Center(
                          child: Text(
                            'Data belum cukup',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : CustomPaint(
                          size: Size.infinite,
                          painter: _CycleLinePainter(points: bars),
                        ),
                ),
              ],
            ),
          ),
          // Bagian nama bulan: pink solid
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            color: const Color(0xFFFF5FA8),
            child: bars.isEmpty
                ? const SizedBox(height: 16)
                : Row(
                    children: bars
                        .map(
                          (b) => Expanded(
                            child: Text(
                              b.monthLabel,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _CycleLinePainter extends CustomPainter {
  final List<CycleBarPoint> points;

  _CycleLinePainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final values = points.map((p) => p.value).toList();
    final minV = values.reduce((a, b) => a < b ? a : b).toDouble();
    final maxV = values.reduce((a, b) => a > b ? a : b).toDouble();
    // Skala mengikuti data (minimal 4 hari), supaya naik turunnya terlihat.
    final midV = (minV + maxV) / 2;
    final span = (maxV - minV) < 4 ? 4.0 : (maxV - minV);
    final n = points.length;
    const topPad = 10.0;
    const bottomPad = 10.0;
    final chartHeight = size.height - topPad - bottomPad;
    // Tiap titik ada di tengah kolom, sejajar dengan nama bulannya.
    final columnWidth = size.width / n;

    Offset offsetFor(int i) {
      final x = columnWidth * (i + 0.5);
      // Data hanya memakai 70% tinggi grafik supaya tidak mentok bawah.
      final normalized = 0.5 + (points[i].value - midV) / span * 0.7;
      final y = topPad + chartHeight - (normalized * chartHeight);
      return Offset(x, y);
    }

    final path = Path();
    for (int i = 0; i < n; i++) {
      final o = offsetFor(i);
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }

    final linePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    for (int i = 0; i < n; i++) {
      final o = offsetFor(i);
      final isOutOfRange = points[i].value < 21 || points[i].value > 35;

      if (isOutOfRange) {
        canvas.drawCircle(o, 11, Paint()..color = Colors.white);
        canvas.drawCircle(o, 8, Paint()..color = const Color(0xFFFFF0BF));
      } else {
        canvas.drawCircle(o, 7, Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CycleLinePainter oldDelegate) => true;
}

// ---------------------------------------------------------------------------
// CARD 3: Kesimpulan pola siklus
// ---------------------------------------------------------------------------

class _CycleConclusionCard extends StatelessWidget {
  final CycleAnalysisResult result;

  const _CycleConclusionCard({required this.result});

  static const Color _cream = Color(0xFFFFF6DF);
  static const Color _titleGold = Color(0xFFB4860B);
  static const Color _bodyBrown = Color(0xFF7A6A3D);
  static const Color _headBrown = Color(0xFF3B2F0B);
  static const Color _normalGreen = Color(0xFF1E7E5A);
  static const Color _warnAmber = Color(0xFFB45309);

  @override
  Widget build(BuildContext context) {
    final bool normal = result.hasEnoughData && result.isRegularOverall;
    final String headline = !result.hasEnoughData
        ? 'Data Belum Cukup'
        : (normal ? 'Siklus Normal' : 'Siklus Tidak Teratur');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cream,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Judul ditengah, dibingkai seperti banner (referensi foto 4)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFF1D98A), width: 1.4),
              ),
              child: Text(
                'KESIMPULAN POLA SIKLUSMU',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: _titleGold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              headline,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: normal ? _normalGreen : _warnAmber,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: Color(0xFFF1E3B8), height: 1),
          const SizedBox(height: 14),
          ..._buildPoints(),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF1E3B8), height: 1),
          const SizedBox(height: 12),
          Text(
            'Ini gambaran dari datamu, bukan diagnosis medis.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _titleGold,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPoints() {
    final completedBars = result.bars.where((b) => !b.isLatest).toList();
    final totalCompleted = completedBars.length;
    final outOfRange =
        completedBars.where((b) => b.value < 21 || b.value > 35).toList();

    // Poin 1: variasi siklus di luar rentang normal
    final String point1Title = totalCompleted == 0
        ? 'Belum ada siklus lengkap untuk dianalisis'
        : '${outOfRange.length} dari $totalCompleted siklus di luar rentang normal (21-35 hari)';
    final String point1Sub = outOfRange.isEmpty
        ? 'Semua siklus yang tercatat berada dalam rentang normal.'
        : outOfRange.map((b) => '${b.monthLabel} (${b.value} hari)').join(' dan ') + '.';

    // Poin 2: selisih antar siklus
    String point2Title = '-';
    String point2Sub = 'Data belum cukup untuk menghitung selisih siklus.';
    if (result.shortestDays != null && result.longestDays != null) {
      final diff = result.longestDays! - result.shortestDays!;
      point2Title = 'Selisih antar siklus $diff hari';
      point2Sub =
          'Siklus terpendek ${result.shortestDays} hari dan terpanjang ${result.longestDays} hari. '
          'Selisih lebih dari sekitar 7-9 hari umumnya dianggap tidak teratur.';
    }

    // Poin 3: lama haid rata-rata
    String point3Title = '-';
    String point3Sub = 'Durasi haid belum tercatat.';
    if (result.periodDurationDays != null) {
      final d = result.periodDurationDays!;
      point3Title = 'Lama haid rata-rata $d hari';
      point3Sub = d <= 8
          ? 'Masih dalam rentang umum, yaitu sampai 8 hari.'
          : 'Lebih dari rentang umum (8 hari), tergolong haid memanjang.';
    }

    // Poin 4: indikasi gangguan, ditulis langsung seperti poin lainnya
    final disruptions = result.disruptions;
    final String point4Title = disruptions.isEmpty
        ? 'Tidak ada indikasi gangguan menstruasi'
        : 'Indikasi ${disruptions.map((d) => d.label).join(' dan ')}';
    final String point4Sub = disruptions.isEmpty
        ? 'Dari data di atas belum terlihat tanda gangguan khusus.'
        : disruptions.map((d) {
            // Nama hanya diulang kalau indikasinya lebih dari satu
            final prefix = disruptions.length > 1 ? '${d.label}: ' : '';
            return '$prefix${d.reason}\n'
                'Kemungkinan penyebab: ${d.causes.join(', ')}.\n'
                'Saran: ${d.suggestion}';
          }).join('\n\n');

    return [
      _NumberedPoint(
        number: 1,
        badgeColor: const Color(0xFFFF6FA8),
        title: point1Title,
        subtitle: point1Sub,
      ),
      const SizedBox(height: 14),
      _NumberedPoint(
        number: 2,
        badgeColor: const Color(0xFFF6C84C),
        title: point2Title,
        subtitle: point2Sub,
      ),
      const SizedBox(height: 14),
      _NumberedPoint(
        number: 3,
        badgeColor: const Color(0xFF4CC2A6),
        title: point3Title,
        subtitle: point3Sub,
      ),
      const SizedBox(height: 14),
      _NumberedPoint(
        number: 4,
        badgeColor: const Color(0xFF8E7BEF),
        title: point4Title,
        subtitle: point4Sub,
      ),
    ];
  }
}

class _NumberedPoint extends StatelessWidget {
  final int number;
  final Color badgeColor;
  final String title;
  final String subtitle;

  const _NumberedPoint({
    required this.number,
    required this.badgeColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$number',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: _CycleConclusionCard._headBrown,
                  height: 1.3,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  subtitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: _CycleConclusionCard._bodyBrown,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}