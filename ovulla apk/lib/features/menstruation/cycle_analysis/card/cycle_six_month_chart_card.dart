import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/cycle_analysis_models.dart';
import 'package:ovulla/features/menstruation/my_cycle/my_cycle_home_section.dart';

class CycleSixMonthChartCard extends StatelessWidget {
  final CycleHistoryAnalysisData analysis;

  const CycleSixMonthChartCard({super.key, required this.analysis});

  static const Color _cardWhite = Color(0xFFFFFFFF);
  static const Color _textBlack = Color(0xFF111111);
  static const Color _textGrey = Color(0xFF6B7280);
  static const Color _ultraSoftDivider = Color(0xFFF1F4F9);
  static const Color _barPink = Color(0xFFFF3B8D);
  static const Color _amberBg = Color(0xFFFEF3C7);
  static const Color _amberText = Color(0xFFB45309);
  static const Color _greenBg = Color(0xFFE3F5EC);
  static const Color _greenText = Color(0xFF1E7E5A);

  String _shortMonth(DateTime d) =>
      MyCycleDataHelper.shortMonthsId[(d.month - 1).clamp(0, 11)];

  List<_UserDisruptionItem> _buildUserDisruptions(
    List<CycleSummaryRecord> cycles,
  ) {
    final completed = cycles.where((c) => !c.isCurrent).toList();
    final ongoing = cycles.where((c) => c.isCurrent).toList();
    final items = <_UserDisruptionItem>[];

    final longOngoing =
        ongoing.where((c) => c.cycleDurationDays >= 90).toList();
    if (longOngoing.isNotEmpty) {
      final days = longOngoing.first.cycleDurationDays;
      final month = _shortMonth(longOngoing.first.startDate);
      items.add(
        _UserDisruptionItem(
          title: 'Indikasi Amenore',
          reason:
              'Siklus berjalan sejak $month sudah mencapai $days hari (≥ 90 hari) tanpa catatan haid baru.',
          description:
              'Perlu dipantau dan dikonsultasikan ke dokter (termasuk menyingkirkan kehamilan bila relevan).',
        ),
      );
    }

    final shortCycles =
        completed.where((c) => c.cycleDurationDays < 21).toList();
    if (shortCycles.isNotEmpty) {
      final detail = shortCycles
          .map((c) => '${_shortMonth(c.startDate)} ${c.cycleDurationDays}h')
          .join(', ');
      items.add(
        _UserDisruptionItem(
          title: 'Polimenore (Siklus Pendek)',
          reason: 'Tercatat siklus < 21 hari pada $detail.',
          description:
              'Dapat berkaitan dengan fluktuasi hormon atau fase luteal yang lebih singkat.',
        ),
      );
    }

    final longCycles =
        completed.where((c) => c.cycleDurationDays > 35).toList();
    if (longCycles.isNotEmpty) {
      final detail = longCycles
          .map((c) => '${_shortMonth(c.startDate)} ${c.cycleDurationDays}h')
          .join(', ');
      items.add(
        _UserDisruptionItem(
          title: 'Oligomenore (Siklus Panjang)',
          reason: 'Tercatat siklus > 35 hari pada $detail.',
          description:
              'Sering dikaitkan dengan ovulasi tertunda, stres, gangguan tiroid, atau PCOS.',
        ),
      );
    }

    final irregularPairs = <String>[];
    for (int i = 1; i < completed.length; i++) {
      final prev = completed[i - 1];
      final curr = completed[i];
      final diff = (curr.cycleDurationDays - prev.cycleDurationDays).abs();
      if (diff >= 7) {
        irregularPairs.add(
          '${_shortMonth(prev.startDate)} (${prev.cycleDurationDays}h) → ${_shortMonth(curr.startDate)} (${curr.cycleDurationDays}h, selisih $diff hr)',
        );
      }
    }
    if (irregularPairs.isNotEmpty) {
      items.add(
        _UserDisruptionItem(
          title: 'Siklus Tidak Teratur',
          reason: 'Selisih antar-siklus ≥ 7 hari: ${irregularPairs.join('; ')}.',
          description:
              'Pola jarak haid kurang konsisten sehingga prediksi masa subur bisa bergeser.',
        ),
      );
    }

    final prolongedPeriods =
        cycles.where((c) => c.periodDurationDays > 8).toList();
    if (prolongedPeriods.isNotEmpty) {
      final detail = prolongedPeriods
          .map((c) => '${_shortMonth(c.startDate)} ${c.periodDurationDays}h')
          .join(', ');
      items.add(
        _UserDisruptionItem(
          title: 'Haid Memanjang',
          reason: 'Lama haid > 8 hari pada $detail.',
          description:
              'Sebaiknya dievaluasi tenaga medis bila berlangsung berulang atau disertai lemas.',
        ),
      );
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final cycles = analysis.sixMonthCycles;
    final bool hasEnoughData = cycles.length >= 3;
    final List<_UserDisruptionItem> disruptions = _buildUserDisruptions(cycles);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _ultraSoftDivider, width: 1),
        boxShadow: [
          BoxShadow(
            color: _textBlack.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Analisis Gangguan Menstruasi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textBlack,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: !hasEnoughData
                      ? const Color(0xFFF3F4F6)
                      : disruptions.isEmpty
                          ? _greenBg
                          : _amberBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  !hasEnoughData
                      ? 'Belum cukup'
                      : disruptions.isEmpty
                          ? 'Normal'
                          : '${disruptions.length} indikasi',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: !hasEnoughData
                        ? _textGrey
                        : disruptions.isEmpty
                            ? _greenText
                            : _amberText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Rata-rata siklus tercatat: ${analysis.averageCycleDays} hari',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: analysis.isOverallNormal
                  ? _textGrey
                  : const Color(0xFF1D4ED8),
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 0.8, color: _ultraSoftDivider),
          const SizedBox(height: 12),

          if (!hasEnoughData)
            Text(
              'Data siklus belum cukup (minimal 3 bulan) untuk menyimpulkan indikasi gangguan secara akurat. ${analysis.chartEducationSummary}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: _textGrey,
              ),
            )
          else if (disruptions.isEmpty)
            Text(
              'Tidak ada indikasi gangguan mencolok berdasarkan panjang siklus, selisih antar-siklus, maupun lama haid yang tercatat. ${analysis.chartEducationSummary}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: _textGrey,
              ),
            )
          else
            Column(
              children: [
                for (int i = 0; i < disruptions.length; i++) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _amberText.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          disruptions[i].title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _amberText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Alasan: ${disruptions[i].reason}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: _textBlack,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          disruptions[i].description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                            color: _textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < disruptions.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),

          const SizedBox(height: 10),
          Text(
            'Catatan: Hasil ini berupa indikasi pola awal, bukan diagnosis medis.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: _barPink.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserDisruptionItem {
  final String title;
  final String reason;
  final String description;

  const _UserDisruptionItem({
    required this.title,
    required this.reason,
    required this.description,
  });
}