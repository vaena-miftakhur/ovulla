import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';
import 'package:ovulla/features/promil/sperma_screening/screens/sperma_screening_screen.dart';

const Color _pink = Color(0xFFFD36AB);
const Color _pinkShadow = Color(0xFFB81275);
const Color _navy = Color(0xFF011837);
const Color _grey = Color(0xFF5F5B73);

class SpermaScreeningHomeCard extends StatelessWidget {
  final SpermaScreeningResult? latestResult;
  final ValueChanged<SpermaScreeningResult>? onResultSaved;

  /// Tidak dipakai di desain gauge, dipertahankan supaya pemanggil lama
  /// tidak error.
  final String imageAsset;

  /// Samakan dengan jumlah pertanyaan di SpermaScreeningScreen.
  final int questionCount;

  const SpermaScreeningHomeCard({
    super.key,
    this.latestResult,
    this.onResultSaved,
    this.imageAsset = 'assets/image/fertility.png',
    this.questionCount = 7,
  });

  Future<void> _openScreening(BuildContext context) async {
    final response = await Navigator.push<Object?>(
      context,
      MaterialPageRoute(builder: (_) => const SpermaScreeningScreen()),
    );

    if (response is SpermaScreeningResult) {
      onResultSaved?.call(response);
    } else if (response is Map && response['result'] is SpermaScreeningResult) {
      onResultSaved?.call(response['result'] as SpermaScreeningResult);
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusBadge = latestResult == null
        ? null
        : switch (latestResult!.riskLevel) {
            SpermaRiskLevel.tinggi => 'Beresiko',
            SpermaRiskLevel.sedang => 'Perlu Perhatian',
            SpermaRiskLevel.rendah => 'Normal',
          };

    // Posisi jarum: 0 = paling kiri, 1 = paling kanan.
    final needleValue = latestResult == null
        ? 0.5
        : switch (latestResult!.riskLevel) {
            SpermaRiskLevel.rendah => 1 / 12,
            SpermaRiskLevel.sedang => 0.5,
            SpermaRiskLevel.tinggi => 11 / 12,
          };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Cek Kesuburan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jawab $questionCount pertanyaan, lihat kamu di sisi mana',
            style: const TextStyle(fontSize: 14, color: _grey),
          ),
          if (statusBadge != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _pink.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Hasil terakhir: $statusBadge',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _pinkShadow,
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 230),
              child: AspectRatio(
                aspectRatio: 2 / 1.11,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.5, end: needleValue),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutBack,
                  builder: (context, value, _) => CustomPaint(
                    painter: _GaugePainter(
                      value: value,
                      fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: _StartButton(
              label: latestResult == null ? 'Mulai Tes' : 'Tes Ulang',
              onTap: () => _openScreening(context),
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'Gambaran awal, bukan diagnosis dokter',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _grey),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _StartButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(40);

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_pink, Color(0xFFE61E95)],
          ),
          boxShadow: const [
            BoxShadow(color: _pinkShadow, offset: Offset(0, 4)),
          ],
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            width: 180,
            height: 42,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final String? fontFamily;

  const _GaugePainter({required this.value, this.fontFamily});

  static const List<Color> _segments = [
    Color(0xFFFFE6F5),
    Color(0xFFFFD2EC),
    Color(0xFFFEBCE2),
    Color(0xFFFD36AB),
    Color(0xFFE11F93),
    Color(0xFFB81275),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final outer = size.width / 2;
    final inner = outer * 0.48;
    final center = Offset(outer, outer);
    const sweep = math.pi / 6;

    // Enam segmen setengah lingkaran.
    for (var i = 0; i < _segments.length; i++) {
      final start = math.pi + sweep * i;
      final path = Path()
        ..arcTo(
          Rect.fromCircle(center: center, radius: outer),
          start,
          sweep,
          true,
        )
        ..arcTo(
          Rect.fromCircle(center: center, radius: inner),
          start + sweep,
          -sweep,
          false,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = _segments[i]);
    }

    // Celah putih di tengah.
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, center.dy - inner),
      Paint()
        ..color = Colors.white
        ..strokeWidth = outer * 0.06,
    );

    _drawLabel(canvas, center, outer, math.pi * 1.25, 'Normal', _navy);
    _drawLabel(canvas, center, outer, math.pi * 1.75, 'Berpotensi', Colors.white);

    // Jarum.
    final hub = outer * 0.11;
    final length = outer * 0.87;
    final tip = outer * 0.015;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate((value - 0.5) * math.pi);
    final needle = Path()
      ..moveTo(-hub * 0.65, 0)
      ..lineTo(-tip, -length)
      ..quadraticBezierTo(0, -length - tip * 2, tip, -length)
      ..lineTo(hub * 0.65, 0)
      ..close();
    canvas.drawPath(needle, Paint()..color = _navy);
    canvas.restore();

    canvas.drawCircle(center, hub, Paint()..color = _navy);
    canvas.drawCircle(center, hub * 0.36, Paint()..color = Colors.white);
  }

  void _drawLabel(
    Canvas canvas,
    Offset center,
    double outer,
    double angle,
    String text,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: outer * 0.13,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final radius = outer * 0.74;
    canvas.save();
    canvas.translate(
      center.dx + math.cos(angle) * radius,
      center.dy + math.sin(angle) * radius,
    );
    canvas.rotate(angle + math.pi / 2);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.fontFamily != fontFamily;
}