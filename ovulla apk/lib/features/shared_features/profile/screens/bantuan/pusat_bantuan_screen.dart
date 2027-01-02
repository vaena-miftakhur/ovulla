import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class PusatBantuanScreen extends StatefulWidget {
  const PusatBantuanScreen({super.key});

  @override
  State<PusatBantuanScreen> createState() => _PusatBantuanScreenState();
}

class _PusatBantuanScreenState extends State<PusatBantuanScreen> {
  final Set<int> _expandedIndices = {};

  static const List<({String q, String a})> _faqs = [
    (
      q: 'Bagaimana cara mengganti mode Siklus, Pencegahan, atau Promil?',
      a: 'Pilih mode langsung pada bagian MODE di halaman Profil untuk menyesuaikan pengingat dan tampilan utama.',
    ),
    (
      q: 'Apakah hasil skrining menggantikan diagnosis dokter?',
      a: 'Tidak. Hasil skrining merupakan panduan edukasi awal dan tetap disarankan berkonsultasi dengan tenaga medis.',
    ),
  ];

  void _toggle(int index) {
    setState(() {
      if (_expandedIndices.contains(index)) {
        _expandedIndices.remove(index);
      } else {
        _expandedIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Pusat Bantuan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        itemCount: _faqs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final item = _faqs[index];
          final isExpanded = _expandedIndices.contains(index);

          return Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(
                color: isExpanded
                    ? ProfilePalette.pinkAccent.withValues(alpha: 0.45)
                    : const Color(0xFFDCE7F7),
              ),
            ),
            child: InkWell(
              onTap: () => _toggle(index),
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            item.q,
                            style: GoogleFonts.plusJakartaSans(
                              color: ProfilePalette.navyCard,
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isExpanded
                                  ? ProfilePalette.pinkAccent.withValues(
                                      alpha: 0.14,
                                    )
                                  : ProfilePalette.pageBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 22,
                              color: isExpanded
                                  ? ProfilePalette.pinkAccent
                                  : ProfilePalette.navyCard,
                            ),
                          ),
                        ),
                      ],
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: Color(0xFFE6EEF9),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item.a,
                              style: GoogleFonts.plusJakartaSans(
                                color: ProfilePalette.navyCard.withValues(
                                  alpha: 0.78,
                                ),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      crossFadeState: isExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 200),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}