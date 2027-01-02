import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/contraception/daily_guide/model/pencegahan_daily_guidance.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

enum _Risk {
  low('Rendah', 'Peluang lebih kecil', Color(0xFF0B6B62), 0.17),
  medium('Sedang', 'Mulai waspada', Color(0xFF80500A), 0.50),
  high('Tinggi', 'Masa subur', Color(0xFFAD2F3B), 0.83);

  const _Risk(this.label, this.caption, this.color, this.position);

  final String label;
  final String caption;
  final Color color;
  final double position;
}

class PencegahanDailyGuidanceCard extends StatelessWidget {
  final PencegahanDailyGuidance guidance;
  final int cycleDay;
  final int cycleLength;

  const PencegahanDailyGuidanceCard({
    super.key,
    required this.guidance,
    required this.cycleDay,
    this.cycleLength = 28,
  });

  static const Color _ink = Color(0xFF0B1028);
  static const Color _soft = Color(0xFF3D4A63);

  TextStyle _text(double size, FontWeight weight, [Color color = _ink]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    // Ikut berubah saat tanggal haid diisi lewat kuesioner atau kalender
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: CycleDataStore.data,
      builder: (context, data, _) => _buildCard(data),
    );
  }

  Widget _buildCard(Map<String, dynamic>? data) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final record =
        data == null ? null : MenstrualCycleRecord.fromQuestionnaire(data);

    final length = record?.cycleLength ?? cycleLength;
    final day = record?.cycleDayOf(today) ?? cycleDay;
    // Pengguna mode pencegahan tetap mendapat pesan pencegahan
    final isPrevention = data?['mode'] == AppMode.pencegahan;

    final fromOvulation = day - (length - 14);
    final risk = fromOvulation >= -5 && fromOvulation <= 1
        ? _Risk.high
        : fromOvulation >= -8 && fromOvulation <= 4
            ? _Risk.medium
            : _Risk.low;

    // Kalimat yang menjelaskan posisi bar saat ini
    final message = isPrevention
        ? guidance.summary
        : switch (risk) {
            _Risk.low =>
              'Peluang hamilmu saat ini sedang rendah. Hari ini masih di luar perkiraan masa subur.',
            _Risk.medium =>
              'Peluang hamilmu saat ini di tingkat sedang. Hari ini sudah dekat dengan masa subur.',
            _Risk.high =>
              'Peluang hamilmu saat ini sedang tinggi. Kamu ada di perkiraan masa subur, waktu terbaik untuk berdua.',
          };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFE6ECF5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: _ink.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPrevention ? 'Risiko Kehamilan' : 'Peluang Hamil',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            label: isPrevention
                ? 'Perkiraan risiko kehamilan: ${risk.label}'
                : 'Perkiraan peluang hamil: ${risk.label}',
            child: _RiskBar(position: risk.position),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final level in _Risk.values)
                Expanded(
                  child: Text(
                    level.label,
                    textAlign: TextAlign.center,
                    style: _text(
                      11,
                      level == risk ? FontWeight.w800 : FontWeight.w600,
                      level == risk ? level.color : _soft,
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: _ink.withValues(alpha: 0.12)),
          ),
          Text(
            message,
            style: _text(13, FontWeight.w500, _soft).copyWith(height: 1.5),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, size: 15, color: _soft),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isPrevention
                      ? 'Ini perkiraan kalender, bukan jaminan aman. Tetap gunakan kontrasepsi, termasuk saat risiko rendah.'
                      : 'Ini perkiraan kalender, bukan kepastian. Tes ovulasi bisa membantu memastikan masa suburmu.',
                  style: _text(
                    11,
                    FontWeight.w600,
                    _soft,
                  ).copyWith(height: 1.45),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bar gradasi yang lebih ringkas dengan garis skala dan penunjuk putih.
class _RiskBar extends StatelessWidget {
  const _RiskBar({required this.position});

  final double position;

  static const _colors = [
    Color(0xFF6F7BF7),
    Color(0xFF52CDBF),
    Color(0xFFE9C443),
    Color(0xFFF5995F),
    Color(0xFFF06B70),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(colors: _colors),
                border: Border.all(color: Colors.white70),
                boxShadow: const [
                  BoxShadow(color: Color(0x306F7BF7), blurRadius: 8),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  7,
                  (_) => Container(width: 1, height: 10, color: Colors.white60),
                ),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: position),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, value, child) => Transform.translate(
                offset: Offset(value * constraints.maxWidth - 3, 0),
                child: child,
              ),
              child: Container(
                width: 6,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x800B1028), blurRadius: 5),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}