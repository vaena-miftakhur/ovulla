import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/pcos_screening/data/pcos_screening_data.dart';
import 'package:ovulla/features/promil/pcos_screening/models/pcos_screening_result.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/pcos_step_base.dart';

class PcosScreeningResultScreen extends StatelessWidget {
  final PcosScreeningResult result;
  final Map<String, int> answersByQuestionId;
  final VoidCallback? onRestart;
  final void Function(PcosScreeningResult result)? onSave;
  final String? homeRouteName;

  const PcosScreeningResultScreen({
    super.key,
    required this.result,
    required this.answersByQuestionId,
    this.onRestart,
    this.onSave,
    this.homeRouteName,
  });

  static const Color _softBlue = Color(0xFFD6E9FF);

  String _labelForKey(String key) {
    return switch (key) {
      'bmi' => 'BMI',
      'kista_ovarium' => 'Kista Ovarium',
      'mood_swing_haid' => 'Mood Swing',
      'stres_mental' => 'Stres',
      'insomnia' => 'Insomnia',
      _ => key.replaceAll('_', ' '),
    };
  }

  /// Mengambil faktor jawaban yang berpotensi memicu risiko (skor >= 2).
  List<MapEntry<String, String>> _triggerInputs() {
    final triggers = <MapEntry<String, String>>[];
    for (final q in PcosScreeningData.questions) {
      final score = answersByQuestionId[q.id];
      if (score != null && score >= 2) {
        triggers.add(MapEntry(_labelForKey(q.id), 'Skor $score'));
      }
    }
    return triggers;
  }

  String _compactDisclaimer(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Hasil skrining ini edukasi awal berbasis gejala & gaya hidup, bukan pengganti diagnosis medis atau USG dokter.';
    }
    return trimmed.length > 155
        ? '${trimmed.substring(0, 152).trim()}...'
        : trimmed;
  }

  void _saveAndReturnToHome(BuildContext context) {
    if (onSave != null) {
      onSave!(result);
      return;
    }

    if (homeRouteName != null && homeRouteName!.isNotEmpty) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        homeRouteName!,
        (route) => false,
        arguments: result,
      );
      return;
    }

    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeText = switch (result.riskLevel) {
      PcosRiskLevel.tinggi => 'Beresiko',
      PcosRiskLevel.sedang => 'Perlu Perhatian',
      PcosRiskLevel.rendah => 'Normal',
    };

    final triggers = _triggerInputs();
    final softGrey = PcosStepPalette.slateBody.withValues(alpha: 0.62);

    return Scaffold(
      backgroundColor: PcosStepPalette.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: PcosStepPalette.navyInk,
        centerTitle: true,
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 22),
          child: Center(
            child: Semantics(
              button: true,
              label: 'Kembali',
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: PcosStepPalette.navyInk.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 17,
                    color: PcosStepPalette.navyInk,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Hasil Skrining',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: PcosStepPalette.navyInk,
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: PcosStepPalette.pageBg,
          border: Border(
            top: BorderSide(color: PcosStepPalette.borderSoft, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: SizedBox(
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () => _saveAndReturnToHome(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PcosStepPalette.pinkAccent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(
                        'Simpan',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                if (onRestart != null) ...[
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 66,
                    height: 58,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        onRestart!.call();
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: PcosStepPalette.cardBg,
                        foregroundColor: PcosStepPalette.pinkAccent,
                        side: const BorderSide(
                          color: PcosStepPalette.pinkBorder,
                          width: 1.4,
                        ),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Icon(Icons.refresh_rounded, size: 24),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _ResultEnvelopeCard(
                badgeText: badgeText,
                headline: result.headline,
                envelopeColor: PcosStepPalette.pinkAccent,
                sheetColor: PcosStepPalette.navyInk,
              ),
              const SizedBox(height: 16),
              Text(
                'Pemicu utama risiko dari data Anda:',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                  color: PcosStepPalette.slateBody,
                ),
              ),
              const SizedBox(height: 10),
              if (triggers.isNotEmpty)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final item in triggers)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: PcosStepPalette.pinkSoft,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: PcosStepPalette.pinkBorder),
                        ),
                        child: Text(
                          '${item.key}: ${item.value}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: PcosStepPalette.pinkAccent,
                          ),
                        ),
                      ),
                  ],
                )
              else
                Text(
                  'Tidak ada faktor pemicu dominan terdeteksi.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: softGrey,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _StampOutlinedCard(
            borderColor: PcosStepPalette.navyInk,
            fillColor: PcosStepPalette.pinkAccent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rekomendasi Kesehatan Medis',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(result.nextSteps.length, (i) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == result.nextSteps.length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: _softBlue,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${i + 1}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: PcosStepPalette.navyInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 1.5),
                            child: Text(
                              result.nextSteps[i],
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: softGrey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _compactDisclaimer(result.disclaimer),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: softGrey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResultEnvelopeCard extends StatelessWidget {
  final String badgeText;
  final String headline;
  final Color envelopeColor;
  final Color sheetColor;

  const _ResultEnvelopeCard({
    required this.badgeText,
    required this.headline,
    required this.envelopeColor,
    required this.sheetColor,
  });

  static const double _maxWidth = 252;
  static const double _frontHeight = 96;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _EnvelopeBackPainter(
                color: envelopeColor,
                frontHeight: _frontHeight,
              ),
            ),
          ),
          // Kertas hasil: tingginya mengikuti teks.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 34, 16, _frontHeight - 60),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 72),
              decoration: BoxDecoration(
                color: sheetColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    badgeText,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _frontHeight,
            child: CustomPaint(
              painter: _EnvelopeFrontPainter(color: envelopeColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bagian belakang amplop: tutup segitiga yang terbuka + badan.
class _EnvelopeBackPainter extends CustomPainter {
  final Color color;
  final double frontHeight;

  const _EnvelopeBackPainter({required this.color, required this.frontHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final base = size.height - frontHeight;

    final flap = Path()
      ..moveTo(0, base)
      ..lineTo(w / 2 - 10, 6)
      ..quadraticBezierTo(w / 2, 0, w / 2 + 10, 6)
      ..lineTo(w, base)
      ..close();
    canvas.drawPath(flap, Paint()..color = color);

    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(0, base, w, size.height),
        bottomLeft: const Radius.circular(18),
        bottomRight: const Radius.circular(18),
      ),
      Paint()..color = Color.lerp(color, Colors.black, 0.18)!,
    );
  }

  @override
  bool shouldRepaint(_EnvelopeBackPainter old) =>
      old.color != color || old.frontHeight != frontHeight;
}

/// Bagian depan amplop dengan mulut berbentuk V.
class _EnvelopeFrontPainter extends CustomPainter {
  final Color color;

  const _EnvelopeFrontPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final front = Path()
      ..moveTo(0, 0)
      ..lineTo(w / 2 - 10, h * 0.5 - 6)
      ..quadraticBezierTo(w / 2, h * 0.5, w / 2 + 10, h * 0.5 - 6)
      ..lineTo(w, 0)
      ..lineTo(w, h - 18)
      ..quadraticBezierTo(w, h, w - 18, h)
      ..lineTo(18, h)
      ..quadraticBezierTo(0, h, 0, h - 18)
      ..close();
    canvas.drawPath(front, Paint()..color = color);

    // Garis lipatan bawah
    canvas.drawPath(
      Path()
        ..moveTo(8, h - 6)
        ..lineTo(w / 2, h * 0.58)
        ..lineTo(w - 8, h - 6),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_EnvelopeFrontPainter old) => old.color != color;
}

/// Kartu surat dengan tepi bergelombang.
class _StampOutlinedCard extends StatelessWidget {
  final Color borderColor;
  final Color fillColor;
  final Widget child;

  const _StampOutlinedCard({
    required this.borderColor,
    required this.fillColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WavyBorderPainter(
        borderColor: borderColor,
        fillColor: fillColor,
      ),
      child: Padding(padding: const EdgeInsets.all(22), child: child),
    );
  }
}

class _WavyBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;

  const _WavyBorderPainter({
    required this.borderColor,
    required this.fillColor,
  });

  static const double _depth = 4.5; // tinggi gelombang
  static const double _step = 18; // lebar setengah gelombang

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(_depth + 1);
    final path = Path()..moveTo(r.left, r.top);

    // Satu sisi: lengkung bergantian keluar dan ke dalam.
    void side(Offset from, Offset to, Offset outward) {
      var count = ((to - from).distance / _step).round();
      if (count.isOdd) count++;
      for (var i = 0; i < count; i++) {
        final end = Offset.lerp(from, to, (i + 1) / count)!;
        final mid = Offset.lerp(from, to, (i + 0.5) / count)!;
        final control = mid + outward * (i.isEven ? _depth * 2 : -_depth * 2);
        path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
      }
    }

    side(r.topLeft, r.topRight, const Offset(0, -1));
    side(r.topRight, r.bottomRight, const Offset(1, 0));
    side(r.bottomRight, r.bottomLeft, const Offset(0, 1));
    side(r.bottomLeft, r.topLeft, const Offset(-1, 0));
    path.close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_WavyBorderPainter old) =>
      old.borderColor != borderColor || old.fillColor != fillColor;
}
