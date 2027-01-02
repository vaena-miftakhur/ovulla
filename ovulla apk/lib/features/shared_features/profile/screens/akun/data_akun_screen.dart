import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/models/user_profile_data.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';

class DataAkunScreen extends StatefulWidget {
  final UserProfileData profile;

  const DataAkunScreen({super.key, required this.profile});

  @override
  State<DataAkunScreen> createState() => _DataAkunScreenState();
}

class _DataAkunScreenState extends State<DataAkunScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _nameCtrl.addListener(_checkChanges);
    _emailCtrl.addListener(_checkChanges);
  }

  void _checkChanges() {
    final changed =
        _nameCtrl.text.trim() != widget.profile.name.trim() ||
        _emailCtrl.text.trim() != widget.profile.email.trim();
    if (changed != _hasChanges && mounted) {
      setState(() => _hasChanges = changed);
    }
  }

  @override
  void dispose() {
    _nameCtrl.removeListener(_checkChanges);
    _emailCtrl.removeListener(_checkChanges);
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _nameCtrl.text.trim().isEmpty
        ? widget.profile.name
        : _nameCtrl.text.trim();
    final displayEmail = _emailCtrl.text.trim().isEmpty
        ? widget.profile.email
        : _emailCtrl.text.trim();

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Data Akun',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Buletan profil di atas
          Center(
            child: Column(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ProfilePalette.pinkAccent.withValues(alpha: 0.35),
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: ProfilePalette.pinkAccent.withValues(
                          alpha: 0.14,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          _initials(displayName),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: ProfilePalette.pinkAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  displayName,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ProfilePalette.navyCard,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  displayEmail,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: ProfilePalette.navyCard.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          _FieldCard(
            label: 'Nama',
            controller: _nameCtrl,
            icon: Icons.person_outline_rounded,
            keyboardType: TextInputType.name,
          ),
          const SizedBox(height: 14),
          _FieldCard(
            label: 'Email',
            controller: _emailCtrl,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 26),

          SizedBox(
            height: 54,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _hasChanges
                    ? ProfilePalette.pinkAccent
                    : const Color(0xFFE2E6EE),
                borderRadius: BorderRadius.circular(999),
              ),
              child: ElevatedButton(
                  onPressed: _hasChanges
                    ? () async {
                        final nama = _nameCtrl.text.trim();
                        final email = _emailCtrl.text.trim();
                        try {
                          await ModeRepository().updateProfile(nama, email);
                          if (!context.mounted) return;
                          Navigator.pop(
                            context,
                            widget.profile.copyWith(name: nama, email: email),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text('$e')));
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9AA3B2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Simpan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldCard extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData icon;
  final TextInputType keyboardType;

  const _FieldCard({
    required this.label,
    required this.controller,
    required this.icon,
    required this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCE7F7)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: ProfilePalette.pageBg,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, size: 21, color: ProfilePalette.navyCard),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: GoogleFonts.plusJakartaSans(
                color: ProfilePalette.navyCard,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: GoogleFonts.plusJakartaSans(
                  color: ProfilePalette.navyCard.withValues(alpha: 0.6),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
                floatingLabelStyle: GoogleFonts.plusJakartaSans(
                  color: ProfilePalette.pinkAccent,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
