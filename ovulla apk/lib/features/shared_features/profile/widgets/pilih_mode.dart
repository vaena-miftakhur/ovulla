import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class ModeSelectorWidget extends StatelessWidget {
  final AppMode selectedMode;
  final ValueChanged<AppMode> onChanged;

  const ModeSelectorWidget({
    super.key,
    required this.selectedMode,
    required this.onChanged,
  });

  static const List<AppMode> _availableModes = [
    AppMode.menstruasi,
    AppMode.promil,
  ];

  String _labelFor(AppMode mode) {
    return switch (mode) {
      AppMode.menstruasi => 'Menstruasi',
      AppMode.promil => 'Promil',
      AppMode.pencegahan => 'Pencegahan',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MODE',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: ProfilePalette.navyCard.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: ProfilePalette.navyCard,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: _availableModes.map((mode) {
              final isSelected = mode == selectedMode;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(mode),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? ProfilePalette.pinkAccent
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _labelFor(mode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? ProfilePalette.textWhite
                            : ProfilePalette.textMuted,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}