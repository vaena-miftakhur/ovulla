import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class HapusAkunScreen extends StatefulWidget {
  const HapusAkunScreen({super.key});

  @override
  State<HapusAkunScreen> createState() => _HapusAkunScreenState();
}

class _HapusAkunScreenState extends State<HapusAkunScreen> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        elevation: 0,
        title: Text(
          'Hapus Akun',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: ProfilePalette.navyCard,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                'Menghapus akun akan menghilangkan seluruh catatan siklus menstruasi, riwayat skrining PCOS/sperma, dan riwayat konsultasi secara permanen.',
                style: GoogleFonts.plusJakartaSans(
                  color: ProfilePalette.textWhite,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              value: _confirmed,
              activeColor: ProfilePalette.pinkAccent,
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Saya memahami data saya akan dihapus permanen.',
                style: GoogleFonts.plusJakartaSans(
                  color: ProfilePalette.navyCard,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              onChanged: (v) => setState(() => _confirmed = v ?? false),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _confirmed ? () => Navigator.pop(context) : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProfilePalette.pinkAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Hapus Akun Permanen',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}