import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/auth/data/screening_repository.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';
import 'package:ovulla/features/promil/sperma_screening/widgets/sperma_step_base.dart';

class SpermaScreeningResultScreen extends StatelessWidget {
  /// Null hanya pada riwayat lama yang tidak menyimpan data lengkap.
  final SpermaScreeningResult? result;
  final Map<String, double> inputs;
  final double? confidencePercent;
  final VoidCallback? onRestart;

  /// Opsional: dipanggil saat Simpan agar caller bisa menyimpan data & menutup wizard ke Home.
  final void Function(Map<String, dynamic> savedPayload)? onSave;

  /// Opsional: nama route Home jika memakai named routing (mis. '/home').
  final String? homeRouteName;

  /// True saat dibuka dari Riwayat: tampilan sama, tanpa tombol Simpan/Ulangi.
  final bool isHistory;

  /// Cadangan untuk riwayat yang tidak punya [result].
  final String? savedStatus;
  final String? savedSummary;

  const SpermaScreeningResultScreen({
    super.key,
    required this.result,
    required this.inputs,
    this.confidencePercent,
    this.onRestart,
    this.onSave,
    this.homeRouteName,
  })  : isHistory = false,
        savedStatus = null,
        savedSummary = null;

  /// Halaman detail dari riwayat skrining.
  const SpermaScreeningResultScreen.riwayat({
    super.key,
    this.result,
    this.inputs = const {},
    this.confidencePercent,
    this.savedStatus,
    this.savedSummary,
  })  : isHistory = true,
        onRestart = null,
        onSave = null,
        homeRouteName = null;

  bool get _isNormal => result != null
      ? result!.riskLevel == SpermaRiskLevel.rendah
      : (savedStatus ?? '').toLowerCase().startsWith('normal');

  String _formatNumber(double val) {
    if (val == val.roundToDouble()) return val.toInt().toString();
    return val.toString();
  }

  String _labelForKey(String key) {
    return switch (key) {
      'usia_pria' => 'Usia',
      'bmi_pria' => 'BMI',
      'tingkat_stres' => 'Stres',
      'kualitas_tidur' => 'Tidur',
      'pria_merokok' => 'Merokok',
      'pria_alkohol' => 'Alkohol',
      'pria_olahraga' => 'Olahraga',
      _ => key.replaceAll('_', ' '),
    };
  }

  /// Hanya mengambil inputan yang berpotensi memicu risiko (bukan semua input).
  List<MapEntry<String, String>> _triggerInputs() {
    final triggers = <MapEntry<String, String>>[];

    void addIf(String key, bool condition) {
      final val = inputs[key];
      if (val != null && condition) {
        triggers.add(MapEntry(_labelForKey(key), _formatNumber(val)));
      }
    }

    addIf('pria_merokok', (inputs['pria_merokok'] ?? 0) == 1);
    addIf('pria_alkohol', (inputs['pria_alkohol'] ?? 0) >= 2);
    addIf('tingkat_stres', (inputs['tingkat_stres'] ?? 0) >= 6);
    addIf('pria_olahraga', (inputs['pria_olahraga'] ?? 1) <= 0);
    addIf('kualitas_tidur', (inputs['kualitas_tidur'] ?? 8) < 6);

    final bmi = inputs['bmi_pria'];
    if (bmi != null && (bmi < 18.5 || bmi >= 25)) {
      triggers.add(MapEntry(_labelForKey('bmi_pria'), _formatNumber(bmi)));
    }

    return triggers;
  }

  List<String> _buildRecommendations() {
    if (result == null) {
      return (savedSummary ?? '')
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();
    }

    if (_isNormal) {
      return const [
        'Pola hidup Anda mendukung kualitas sperma yang baik.',
        'Pertahankan olahraga teratur, waktu tidur cukup, dan hindari stres tinggi.',
      ];
    }

    final merokok = (inputs['pria_merokok'] ?? 0).round();
    final alkohol = inputs['pria_alkohol'] ?? 0;
    final tidur = inputs['kualitas_tidur'] ?? 8;
    final stres = inputs['tingkat_stres'] ?? 0;

    final items = <String>[
      'Terdapat faktor risiko gaya hidup yang berpotensi menurunkan kualitas sperma.',
    ];

    if (merokok == 1) {
      items.add(
        'Kurangi / hentikan kebiasaan merokok (dapat merusak DNA sperma).',
      );
    }
    if (alkohol >= 2) {
      items.add('Batasi konsumsi alkohol (dapat menurunkan motilitas sperma).');
    }
    if (tidur < 6.0) {
      items.add(
        'Perbaiki durasi dan kualitas tidur (minimal 7-8 jam per hari).',
      );
    }
    if (stres >= 6.0) {
      items.add('Kelola stres dengan relaksasi dan istirahat seimbang.');
    }
    items.add(
      'Disarankan melakukan analisis semen laboratorium untuk konfirmasi lanjutan.',
    );

    if (result!.nextSteps.isNotEmpty && items.length == 2) {
      return result!.nextSteps;
    }
    return items;
  }

  String _compactDisclaimer(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'Hasil skrining ini edukasi awal berbasis gaya hidup, bukan pengganti pemeriksaan medis maupun analisis laboratorium.';
    }
    return trimmed.length > 155
        ? '${trimmed.substring(0, 152).trim()}...'
        : trimmed;
  }

  Future<void> _saveAndReturnToHome(BuildContext context) async {
    final label = _isNormal
        ? 'Normal (Potensi Subur)'
        : 'Beresiko (Potensi Gangguan Sperma)';
    final payload = <String, dynamic>{
      'result': result,
      'inputs': Map<String, double>.from(inputs),
      'label': label,
      'confidencePercent': confidencePercent,
    };
    final messenger = ScaffoldMessenger.of(context);

    // simpan ke database
    try {
      await ScreeningRepository().save(
        label: label,
        skor: result!.totalScore,
        skorMaks: result!.maxScore,
        tingkatRisiko: result!.riskLevel.name,
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      return;
    }

    if (!context.mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('Hasil tersimpan di riwayat skrining.')),
    );

    if (onSave != null) {
      onSave!(payload);
    } else if (homeRouteName != null && homeRouteName!.isNotEmpty) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        homeRouteName!,
        (route) => false,
        arguments: payload,
      );
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeText = _isNormal
        ? 'Normal (Potensi Subur)'
        : 'Beresiko (Potensi Gangguan Sperma)';

    final headlineText = confidencePercent != null
        ? 'Keyakinan Prediksi: ${confidencePercent!.toStringAsFixed(2)}%'
        : result?.headline ?? 'Hasil skrining tersimpan';

    final triggers = _triggerInputs();
    final recommendations = _buildRecommendations();
    const navy = Color(0xFF011837);
    const pink = SpermaStepPalette.pinkAccent;
    final softGrey = navy.withValues(alpha: 0.62);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: navy,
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
                    color: navy.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 17,
                    color: navy,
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
            color: navy,
          ),
        ),
      ),
      bottomNavigationBar: isHistory ? null : Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: navy.withValues(alpha: 0.1), width: 1),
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
                        backgroundColor: pink,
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
                        backgroundColor: Colors.white,
                        foregroundColor: pink,
                        side: const BorderSide(color: pink, width: 1.5),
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
                headline: headlineText,
                envelopeColor: pink,
                sheetColor: navy,
              ),
              // Riwayat tanpa data input tidak menampilkan bagian pemicu
              if (result != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Pemicu utama risiko dari data Anda:',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: navy.withValues(alpha: 0.78),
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
                            color: SpermaStepPalette.pinkSoft,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: pink.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            '${item.key}: ${item.value}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: pink,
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
            ],
          ),
          const SizedBox(height: 22),
          _StampOutlinedCard(
            borderColor: pink,
            fillColor: navy,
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
                ...List.generate(recommendations.length, (i) {
                  final text = recommendations[i];

                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: i == recommendations.length - 1 ? 0 : 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            // Bulatan hanya untuk item bernomor
                            color: !_isNormal && i > 0
                                ? SpermaStepPalette.pinkSoft
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            _isNormal ? '✓' : (i == 0 ? '⚠' : '$i'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: pink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 1.5),
                            child: Text(
                              text,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withValues(alpha: 0.94),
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
                  _compactDisclaimer(result?.disclaimer ?? ''),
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
          // Kertas hasil: tingginya mengikuti teks, jadi menentukan
          // tinggi seluruh amplop.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 34, 16, _frontHeight - 60),
            child: Container(
              width: double.infinity,
              // Bawah 72: bagian kertas yang masuk amplop, teks tetap di atasnya.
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

/// Kartu surat dengan tepi berlekuk ke dalam (seperti perangko).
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
      painter: _ScallopBorderPainter(
        borderColor: borderColor,
        fillColor: fillColor,
      ),
      child: Padding(padding: const EdgeInsets.all(22), child: child),
    );
  }
}

class _ScallopBorderPainter extends CustomPainter {
  final Color borderColor;
  final Color fillColor;

  const _ScallopBorderPainter({
    required this.borderColor,
    required this.fillColor,
  });

  static const double _radius = 6; // besar lekukan
  static const double _gap = 7; // jarak antar lekukan (kira-kira)

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(1.2);
    final path = Path()..moveTo(r.left, r.top);

    // Satu sisi: garis lurus diselingi setengah lingkaran yang masuk ke dalam.
    // Jaraknya dibagi rata supaya keempat sudut selalu simetris.
    void side(Offset from, Offset to) {
      final length = (to - from).distance;
      final unit = (to - from) / length;
      final count = ((length - _gap) / (_radius * 2 + _gap)).floor();
      final gap = (length - count * _radius * 2) / (count + 1);

      for (var i = 0; i < count; i++) {
        final start = from + unit * (gap * (i + 1) + _radius * 2 * i);
        final end = start + unit * (_radius * 2);
        path.lineTo(start.dx, start.dy);
        path.arcToPoint(
          end,
          radius: const Radius.circular(_radius),
          clockwise: false,
        );
      }
      path.lineTo(to.dx, to.dy);
    }

    side(r.topLeft, r.topRight);
    side(r.topRight, r.bottomRight);
    side(r.bottomRight, r.bottomLeft);
    side(r.bottomLeft, r.topLeft);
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
  bool shouldRepaint(_ScallopBorderPainter old) =>
      old.borderColor != borderColor || old.fillColor != fillColor;
}