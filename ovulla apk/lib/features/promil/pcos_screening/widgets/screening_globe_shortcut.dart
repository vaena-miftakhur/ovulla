import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ScreeningGlobeShortcut extends StatelessWidget {
  final String imageAsset;
  final String buttonLabel;
  final List<Color> buttonGradient;
  final Color arrowColor;
  final Color ringColor;
  final String? statusBadge;
  final VoidCallback onTap;

  const ScreeningGlobeShortcut({
    super.key,
    required this.imageAsset,
    required this.buttonLabel,
    required this.buttonGradient,
    required this.arrowColor,
    required this.ringColor,
    required this.onTap,
    this.statusBadge,
  });

  static const double _globeSize = 122;
  static const double _baseHeight = 36;
  static const double _overlap = 10;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: _globeSize + _baseHeight - _overlap + 6,
        child: Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            // 1. Dudukan bawah (langsung jadi tempat label + panah, tanpa pill button terpisah)
            Positioned(
              top: _globeSize - _overlap,
              child: Container(
                width: 112,
                height: _baseHeight,
                padding: const EdgeInsets.fromLTRB(10, 4, 6, 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: buttonGradient,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(18),
                  ),
                  border: Border.all(color: ringColor, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: ringColor.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          buttonLabel,
                          maxLines: 1,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: arrowColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Leher penyatu polos (tanpa border sendiri supaya tidak ada garis kotak numpuk)
            Positioned(
              top: _globeSize - 22,
              child: Container(
                width: 74,
                height: 22,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: buttonGradient,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            // 3. Lingkaran / globe aset di atas
            Container(
              width: _globeSize,
              height: _globeSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF011837),
                border: Border.all(color: ringColor, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: ringColor.withValues(alpha: 0.24),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white54,
                          size: 32,
                        ),
                      ),
                    ),
                    // Kilau kaca tipis di kiri atas
                    IgnorePointer(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          width: 56,
                          height: 34,
                          margin: const EdgeInsets.only(left: 14, top: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withValues(alpha: 0.34),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Badge status opsional
            if (statusBadge != null)
              Positioned(
                top: 0,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF011837),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    statusBadge!,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
