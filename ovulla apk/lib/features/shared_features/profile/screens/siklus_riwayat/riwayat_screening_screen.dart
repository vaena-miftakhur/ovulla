import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/screens/siklus_riwayat/riwayat_kesuburan_screen.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class RiwayatScreeningScreen extends StatelessWidget {
  const RiwayatScreeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Riwayat Tes Kesuburan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: const RiwayatKesuburanScreen(showAppBar: false),
    );
  }
}