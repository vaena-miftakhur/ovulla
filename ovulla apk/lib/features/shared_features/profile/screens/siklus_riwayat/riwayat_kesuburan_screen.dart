import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/auth/data/screening_repository.dart';
import 'package:ovulla/features/shared_features/profile/widgets/screening_history_section_card.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class RiwayatKesuburanScreen extends StatelessWidget {
  final bool showAppBar;

  const RiwayatKesuburanScreen({super.key, this.showAppBar = true});

  Future<List<ScreeningRecord>> _load() async {
    final data = await ScreeningRepository().fetchMine();
    return data.map((item) {
      final date = DateTime.parse(item['createdAt']).toLocal();
      return ScreeningRecord(
        id: '${item['id']}',
        category: ScreeningCategory.kesuburan,
        date: date,
        dateLabel: '${date.day}/${date.month}/${date.year}',
        status: item['label'] ?? '-',
        summary: 'Skor ${item['skor']} dari ${item['skorMaks']}',
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<ScreeningRecord>>(
      future: _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        return ScreeningHistoryBody(records: snapshot.data!);
      },
    );

    if (!showAppBar) return body;

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Riwayat Screening Kesuburan',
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
}