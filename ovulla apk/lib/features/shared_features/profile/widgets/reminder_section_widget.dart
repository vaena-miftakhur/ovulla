import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class ReminderSectionWidget extends StatelessWidget {
  final String title;
  final int activeCount;
  final int totalCount;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTapDetail;

  const ReminderSectionWidget({
    super.key,
    this.title = 'Notifikasi pengingat',
    required this.activeCount,
    required this.totalCount,
    required this.enabled,
    required this.onChanged,
    required this.onTapDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PENGINGAT',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: ProfilePalette.navyCard.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 10),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFDCE7F7)),
          ),
          child: InkWell(
            onTap: onTapDetail,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ProfilePalette.pageBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      size: 20,
                      color: ProfilePalette.navyCard,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: ProfilePalette.navyCard,
                          ),
                        ),
                        Text(
                          '$activeCount dari $totalCount notifikasi aktif',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: ProfilePalette.navyCard.withValues(
                              alpha: 0.62,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: enabled,
                    onChanged: onChanged,
                    activeThumbColor: Colors.white,
                    activeTrackColor: ProfilePalette.pinkAccent,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFD6E2F2),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: ProfilePalette.navyCard.withValues(alpha: 0.45),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
