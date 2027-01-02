import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class LogoutButtonWidget extends StatelessWidget {
  final VoidCallback? onLogout;

  const LogoutButtonWidget({super.key, this.onLogout});

  void _handlePress(BuildContext context) {
    onLogout?.call();
    Navigator.of(context).pushNamedAndRemoveUntil('welcome', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => _handlePress(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: ProfilePalette.pinkAccent,
          foregroundColor: ProfilePalette.textWhite,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: Text(
          'Keluar',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
