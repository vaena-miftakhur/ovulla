import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/contraception/daily_guide/model/pencegahan_daily_guidance.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

enum PregnancyRiskLevel {
  low(
    label: 'Rendah',
    badgeText: 'Risiko Rendah',
    bubbleMessage: 'Peluang kehamilan relatif lebih rendah hari ini. Tetap gunakan pengaman untuk perlindungan maksimal.',
    accent: Color(0xFF0B6B62),
  ),
  medium(
    label: 'Sedang',
    badgeText: 'Mulai Waspada',
    bubbleMessage: 'Mendekati jendela subur. Pertimbangkan tunda berhubungan atau gunakan pengaman secara konsisten.',
    accent: Color(0xFFB4690E),
  ),
  high(
    label: 'Tinggi',
    badgeText: 'Masa Subur',
    bubbleMessage: 'Saat ini kamu sedang dalam masa subur. Tunda berhubungan atau gunakan pengaman.',
    accent: Color(0xFFFD36AB),
  );

  const PregnancyRiskLevel({
    required this.label,
    required this.badgeText,
    required this.bubbleMessage,
    required this.accent,
  });

  final String label;
  final String badgeText;
  final String bubbleMessage;
  final Color accent;

  static PregnancyRiskLevel fromCycle({
    required int cycleDay,
    required int cycleLength,
  }) {
    final safeLength = cycleLength.clamp(16, 45);
    final safeDay = cycleDay.clamp(1, safeLength);
    final ovulationDay = (safeLength - 14).clamp(1, safeLength);
    final diff = safeDay - ovulationDay;

    if (diff >= -5 && diff <= 1) return PregnancyRiskLevel.high;
    if (diff >= -8 && diff <= 4) return PregnancyRiskLevel.medium;
    return PregnancyRiskLevel.low;
  }
}

/// Fase siklus dari sudut pandang program hamil
enum _PromilPhase { period, beforeFertile, fertile, afterFertile, late }

class PregnancyRiskDetailPage extends StatelessWidget {
  final PencegahanDailyGuidance guidance;
  final int cycleDay;
  final int cycleLength;

  /// Cadangan kalau [CycleDataStore] masih kosong. Data kuesioner dan
  /// kalender dibaca otomatis dari store.
  final Map<String, dynamic>? questionnaireData;

  const PregnancyRiskDetailPage({
    super.key,
    required this.guidance,
    required this.cycleDay,
    this.cycleLength = 28,
    this.questionnaireData,
  });

  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _yellowWarning = Color(0xFFFFC928);
  static const Color _bg = Color(0xFFF6F9FD);

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des',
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

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Data yang sama dengan halaman Kalender
    final data = CycleDataStore.data.value ?? questionnaireData;
    final record = data == null
        ? null
        : MenstrualCycleRecord.fromQuestionnaire(data);

    final length = (record?.cycleLength ?? cycleLength).clamp(16, 45).toInt();
    final day = (record?.cycleDayOf(today) ?? cycleDay)
        .clamp(1, length)
        .toInt();
    final periodDuration = record?.periodDuration ?? 5;
    final lateDays = record?.overdueDays(today) ?? 0;

    DateTime dateOf(int d) =>
        DateTime(today.year, today.month, today.day + (d - day));

    final ovulationDay = (length - 14).clamp(1, length).toInt();
    final days = List.generate(length, (i) => i + 1);

    var fertileDays = record == null
        ? <int>{}
        : days.where((d) => record.isFertileDate(dateOf(d))).toSet();
    if (fertileDays.isEmpty) {
      fertileDays = days
          .where((d) => d >= ovulationDay - 5 && d <= ovulationDay + 1)
          .toSet();
    }

    final _PromilPhase phase;
    if (lateDays > 0) {
      phase = _PromilPhase.late;
    } else if (day <= periodDuration) {
      phase = _PromilPhase.period;
    } else if (fertileDays.contains(day)) {
      phase = _PromilPhase.fertile;
    } else if (fertileDays.any((d) => d > day)) {
      phase = _PromilPhase.beforeFertile;
    } else {
      phase = _PromilPhase.afterFertile;
    }

    final (badge, message, chance, detail) = switch (phase) {
      _PromilPhase.period => (
        'Masa Haid',
        'Istirahat dulu ya. Siapkan diri untuk masa subur berikutnya.',
        'Peluang rendah',
        'Catat tanggal haidmu di kalender supaya perkiraan masa subur makin tepat. Tetap minum asam folat dan jaga pola makan.',
      ),
      _PromilPhase.beforeFertile => (
        'Menuju Masa Subur',
        'Masa suburmu sebentar lagi. Yuk mulai berhubungan rutin 2–3 kali seminggu.',
        'Peluang mulai naik',
        'Sperma bisa bertahan hingga sekitar 5 hari, jadi berhubungan sebelum masa subur tetap berarti. Siapkan juga strip tes ovulasi.',
      ),
      _PromilPhase.fertile => (
        'Masa Subur',
        'Ini waktu terbaik untuk berdua! Berhubunganlah tiap 1–2 hari.',
        'Peluang tinggi',
        'Kamu ada di perkiraan masa subur. Tes ovulasi (LH) bisa membantu memastikan waktunya. Nikmati saja, tidak perlu tertekan.',
      ),
      _PromilPhase.afterFertile => (
        'Masa Subur Sudah Lewat',
        'Sekarang boleh lebih santai. Frekuensi berhubungan bisa dikurangi sesuai kenyamanan kalian.',
        'Peluang rendah',
        'Tidak ada larangan berhubungan, hanya saja peluang pembuahan di fase ini kecil. Tunggu jadwal haid berikutnya, dan lakukan test pack kalau haid terlambat.',
      ),
      _PromilPhase.late => (
        'Haid Terlambat',
        'Haidmu telat $lateDays hari. Coba tes kehamilan dengan urine pagi.',
        'Saatnya tes',
        'Kalau hasilnya negatif dan haid belum datang, ulangi beberapa hari lagi atau periksakan ke dokter.',
      ),
    };

    final fertileSorted = fertileDays.toList()..sort();
    String fmt(int d) {
      final date = dateOf(d);
      return '${date.day} ${_months[date.month - 1]}';
    }

    final fertileText =
        'Perkiraan masa subur siklus ini: ${fmt(fertileSorted.first)} – ${fmt(fertileSorted.last)}';

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _navy,
        centerTitle: true,
        title: Text(
          'Detail Peluang Hamil',
          style: _font(16.5, FontWeight.w800),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          // 1. Bubble pesan di atas ilustrasi
          Center(
            child: _WarningBubbleCard(badgeText: badge, message: message),
          ),
          const SizedBox(height: 24),

          // 2. Siklus dari kalender dan kuesioner
          Text('Siklus saat ini', style: _font(17, FontWeight.w800)),
          const SizedBox(height: 10),
          _CycleDotsCard(
            cycleLength: length,
            currentDay: day,
            isFertileDay: fertileDays.contains,
            isPeriodDay: (d) => d <= periodDuration,
          ),
          const SizedBox(height: 16),

          // 3. Penjelasan, card navy bermotif
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ColoredBox(
              color: _navy,
              child: CustomPaint(
                painter: const _NavyCardMotifPainter(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _pink,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Hari ke-$day / $length',
                              style: _font(
                                11.5,
                                FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            chance,
                            style: _font(
                              13,
                              FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        detail,
                        style: _font(
                          13.5,
                          FontWeight.w700,
                          color: Colors.white,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        fertileText,
                        style: _font(
                          12.5,
                          FontWeight.w700,
                          color: const Color(0xFFFFB8DF),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Disclaimer di paling bawah
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E6),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _yellowWarning.withValues(alpha: 0.7)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: Color(0xFF9A6700),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Disclaimer: Ini perkiraan berdasarkan kalender siklus, bukan diagnosis medis. Konsultasikan ke dokter jika belum hamil setelah 12 bulan mencoba (6 bulan jika usia 35 tahun ke atas) atau siklusmu tidak teratur.',
                    style: _font(
                      11.5,
                      FontWeight.w600,
                      color: const Color(0xFF5C4308),
                      height: 1.45,
                    ),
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

/// Motif ulir dan kepingan salju pada card navy
class _NavyCardMotifPainter extends CustomPainter {
  const _NavyCardMotifPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final swirl = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    for (final c in [
      Offset(size.width - 34, 30),
      Offset(40, size.height - 16),
    ]) {
      final path = Path()..moveTo(c.dx, c.dy);
      for (var t = 0.02; t <= 1.0; t += 0.02) {
        final offset = Offset.fromDirection(t * 3.5 * math.pi, 46 * t);
        path.lineTo(c.dx + offset.dx, c.dy + offset.dy);
      }
      canvas.drawPath(path, swirl);
    }

    final snow = Paint()
      ..color = Colors.white.withValues(alpha: 0.24)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    for (final p in const [
      Offset(0.07, 0.22),
      Offset(0.58, 0.09),
      Offset(0.93, 0.5),
      Offset(0.7, 0.9),
      Offset(0.34, 0.95),
    ]) {
      final c = Offset(size.width * p.dx, size.height * p.dy);
      for (var k = 0; k < 3; k++) {
        final d = Offset.fromDirection(k * math.pi / 3, 5);
        canvas.drawLine(c - d, c + d, snow);
      }
    }
  }

  @override
  bool shouldRepaint(_NavyCardMotifPainter oldDelegate) => false;
}

/// Bubble pesan singkat di atas ilustrasi alarm.
class _WarningBubbleCard extends StatelessWidget {
  final String badgeText;
  final String message;

  const _WarningBubbleCard({required this.badgeText, required this.message});

  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _bubble = Color(0xFFFFEAF5);

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            decoration: BoxDecoration(
              color: _bubble,
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              children: [
                Text(
                  badgeText,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: _pink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          // Ekor bubble mengarah ke alarm
          const CustomPaint(
            size: Size(26, 14),
            painter: _BubbleTailPainter(color: _bubble),
          ),
          const SizedBox(height: 2),
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: CustomPaint(size: Size(260, 204), painter: _SirenPainter()),
          ),
        ],
      ),
    );
  }
}

/// Lampu dengan hati pink, digambar di kanvas 260 x 204.
class _SirenPainter extends CustomPainter {
  const _SirenPainter();

  static const Color _ink = Color(0xFF0B1E3B);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _dome = Color(0xFFFF97CD);
  static const Color _base = Color(0xFF8FB6C9);
  static const Color _star = Color(0xFF45B7FF);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _line(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Bintang dengan [points] sudut.
  Path _burst(Offset c, double outer, double inner, int points) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outer : inner;
      final a = -math.pi / 2 + i * math.pi / points;
      final p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Gelombang bunyi
    for (var i = 0; i < 3; i++) {
      final r = 14.0 + i * 11;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(66, 62), radius: r),
        math.pi * 0.95,
        math.pi * 0.45,
        false,
        _line(_pink.withValues(alpha: 0.75), 4),
      );
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(196, 148), radius: r),
        -math.pi * 0.05,
        math.pi * 0.45,
        false,
        _line(_pink.withValues(alpha: 0.75), 4),
      );
    }

    // Badan alas
    final body = Path()
      ..moveTo(45, 160)
      ..lineTo(49, 185)
      ..quadraticBezierTo(130, 214, 211, 185)
      ..lineTo(215, 160)
      ..close();
    canvas.drawPath(body, _fill(_base));
    canvas.drawPath(body, _line(_ink, 2.5));

    // Permukaan atas alas
    final top = Rect.fromCenter(
      center: const Offset(130, 160),
      width: 170,
      height: 28,
    );
    canvas.drawOval(top, _fill(const Color(0xFFEAF1F4)));
    canvas.drawOval(top, _line(_ink, 2.5));

    // Kubah lampu
    final dome = Path()
      ..moveTo(63, 160)
      ..lineTo(74, 48)
      ..quadraticBezierTo(79, 12, 130, 12)
      ..quadraticBezierTo(181, 12, 186, 48)
      ..lineTo(197, 160)
      ..quadraticBezierTo(130, 176, 63, 160)
      ..close();
    canvas.drawPath(dome, _fill(_dome));

    canvas.save();
    canvas.clipPath(dome);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 162), width: 140, height: 30),
      _fill(_pink),
    );
    canvas.drawPath(
      _burst(const Offset(130, 92), 62, 30, 14),
      _fill(Colors.white.withValues(alpha: 0.6)),
    );
    canvas.restore();

    canvas.drawPath(dome, _line(_ink, 2.5));
    // Kilap kaca
    canvas.drawLine(
      const Offset(83, 52),
      const Offset(77, 118),
      _line(Colors.white.withValues(alpha: 0.85), 7),
    );

    // Hati pink di tengah lampu
    final heart = Path()
      ..moveTo(130, 126)
      ..cubicTo(74, 92, 92, 48, 130, 74)
      ..cubicTo(168, 48, 186, 92, 130, 126)
      ..close();
    canvas.drawPath(heart, _line(Colors.white, 9));
    canvas.drawPath(heart, _fill(_pink));
    canvas.drawPath(heart, _line(_ink, 2));
    // Kilap kecil di hati
    canvas.drawArc(
      const Rect.fromLTWH(103, 72, 24, 24),
      math.pi * 0.95,
      math.pi * 0.5,
      false,
      _line(Colors.white.withValues(alpha: 0.9), 4),
    );

    // Bintang kecil biru
    for (final (center, r) in const [
      (Offset(188, 36), 12.0),
      (Offset(52, 132), 11.0),
      (Offset(220, 96), 7.0),
      (Offset(56, 20), 6.0),
    ]) {
      final star = _burst(center, r, r * 0.45, 5);
      canvas.drawPath(star, _fill(_star));
      canvas.drawPath(star, _line(_ink, 1.5));
    }
  }

  @override
  bool shouldRepaint(covariant _SirenPainter oldDelegate) => false;
}

class _BubbleTailPainter extends CustomPainter {
  final Color color;

  const _BubbleTailPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.5, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubbleTailPainter oldDelegate) =>
      color != oldDelegate.color;
}

/// Satu baris bulatan sejumlah hari siklus, selalu muat tanpa digeser.
class _CycleDotsCard extends StatelessWidget {
  final int cycleLength;
  final int currentDay;
  final bool Function(int day) isFertileDay;
  final bool Function(int day) isPeriodDay;

  const _CycleDotsCard({
    required this.cycleLength,
    required this.currentDay,
    required this.isFertileDay,
    required this.isPeriodDay,
  });

  static const Color _red = Color(0xFFE11D48);
  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _pink = Color(0xFFFD36AB);
  static const double _labelWidth = 84;
  static const double _currentSize = 18;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD6E2F0), width: 1.5),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final slot = width / cycleLength;
              final dot = (slot * 0.72).clamp(3.0, 11.0);
              final activeX = (currentDay - 0.5) * slot;
              final activeColor = isPeriodDay(currentDay)
                  ? _red
                  : isFertileDay(currentDay)
                      ? _pink
                      : _navy;

              return SizedBox(
                height: 54,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var day = 1; day <= cycleLength; day++)
                      if (day != currentDay)
                        Positioned(
                          left: (day - 0.5) * slot - dot / 2,
                          top: 42 - dot / 2,
                          child: Container(
                            width: dot,
                            height: dot,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: (isPeriodDay(day)
                                      ? _red
                                      : isFertileDay(day)
                                          ? _pink
                                          : _navy)
                                  .withValues(alpha: 0.38),
                            ),
                          ),
                        ),
                    // Posisi saat ini: lebih besar, pekat, dan bercahaya
                    Positioned(
                      left: activeX - _currentSize / 2,
                      top: 42 - _currentSize / 2,
                      child: Container(
                        width: _currentSize,
                        height: _currentSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: activeColor,
                          border: Border.all(color: Colors.white, width: 2.5),
                          boxShadow: [
                            BoxShadow(
                              color: activeColor.withValues(alpha: 0.55),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: (activeX - _labelWidth / 2).clamp(
                        0.0,
                        width - _labelWidth,
                      ),
                      top: 0,
                      width: _labelWidth,
                      child: Container(
                        height: 21,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _navy,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Kamu disini',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: activeX - 5,
                      top: 21,
                      child: const CustomPaint(
                        size: Size(10, 6),
                        painter: _BubbleTailPainter(color: _navy),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(_red, 'Haid'),
              const SizedBox(width: 16),
              _legend(_pink, 'Masa subur'),
              const SizedBox(width: 16),
              _legend(_navy, 'Hari lainnya'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: _navy,
          ),
        ),
      ],
    );
  }
}