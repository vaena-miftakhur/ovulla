import 'package:flutter/material.dart';
import 'package:ovulla/features/promil/pcos_screening/screens/pcos_screening_screen.dart';
import 'package:ovulla/features/promil/pcos_screening/widgets/screening_globe_shortcut.dart';

class PcosScreeningHomeCard extends StatelessWidget {
  final String imageAsset;

  const PcosScreeningHomeCard({
    super.key,
    this.imageAsset = 'assets/image/pcos.png',
  });

  @override
  Widget build(BuildContext context) {
    return ScreeningGlobeShortcut(
      imageAsset: imageAsset,
      buttonLabel: 'Screening PCOS',
      buttonGradient: const [Color(0xFFFF85CF), Color(0xFFFD36AB)],
      arrowColor: const Color(0xFFFD36AB),
      ringColor: const Color(0xFFFD36AB),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PcosScreeningScreen()),
        );
      },
    );
  }
}