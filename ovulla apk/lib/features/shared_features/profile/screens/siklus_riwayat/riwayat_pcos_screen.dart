import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/data/ovulla_mock_data.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';
import 'package:ovulla/features/shared_features/profile/widgets/screening_history_section_card.dart';

class RiwayatPcosScreen extends StatelessWidget {
  final bool showAppBar;

  const RiwayatPcosScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context) {
    final records = OvullaMockData.hasilScreeningPcos
        .map(
          (item) => ScreeningRecord(
            id: item.id,
            userId: item.userId,
            category: ScreeningCategory.pcos,
            date: item.tanggal,
            dateLabel: item.tanggalLabel,
            status: item.label,
            summary: item.ringkasan,
            modelFile: item.modelFile,
            skor: item.skor,
            skorMaks: item.skorMaks,
            confidencePercent: item.confidencePercent,
          ),
        )
        .toList();

    final body = ScreeningHistoryBody(
      category: ScreeningCategory.pcos,
      records: records,
      onTapDetail: (item) => _showDetailSheet(context, item),
    );

    if (!showAppBar) return body;

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Riwayat Screening PCOS',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: body,
    );
  }

  void _showDetailSheet(BuildContext context, ScreeningRecord item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.dateLabel,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: ProfilePalette.navyCard.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.status,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: ProfilePalette.navyCard,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              item.summary,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                height: 1.5,
                color: ProfilePalette.navyCard.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}