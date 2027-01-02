import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/models/profile_models.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class MenuSectionCard extends StatelessWidget {
  final String sectionTitle;
  final List<ProfileMenuItem> items;

  const MenuSectionCard({
    super.key,
    required this.sectionTitle,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle.toUpperCase(),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: ProfilePalette.navyCard.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFDCE7F7)),
          ),
          child: Column(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isLast = index == items.length - 1;
              final fgColor = item.isDestructive
                  ? ProfilePalette.pinkAccent
                  : ProfilePalette.navyCard;

              return Column(
                children: [
                  InkWell(
                    onTap: item.onTap,
                    borderRadius: BorderRadius.vertical(
                      top: index == 0 ? const Radius.circular(24) : Radius.zero,
                      bottom: isLast ? const Radius.circular(24) : Radius.zero,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: item.isDestructive
                                  ? ProfilePalette.pinkAccent.withValues(
                                      alpha: 0.12,
                                    )
                                  : ProfilePalette.pageBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(item.icon, size: 20, color: fgColor),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.title,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: fgColor,
                              ),
                            ),
                          ),
                          if (item.trailingText != null) ...[
                            Text(
                              item.trailingText!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: ProfilePalette.pinkAccent,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: item.isDestructive
                                ? ProfilePalette.pinkAccent
                                : ProfilePalette.navyCard.withValues(
                                    alpha: 0.45,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!isLast)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      indent: 70,
                      endIndent: 16,
                      color: Color(0xFFE6EEF9),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
