import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/onboarding/presentation/widgets/mode_card.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  AppMode? selected;

  Future<void> _selectAndNavigate(AppMode mode) async {
    setState(() => selected = mode);
    await Navigator.pushNamed(context, '/questionnaire', arguments: mode);
    if (mounted) setState(() => selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final bool isAnySelected = selected != null;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Biru langit di atas, memudar ke putih di bawah
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF64B0FF),
              Color(0xFF9CCEFF),
              Color(0xFFDDEEFF),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.22, 0.5, 0.8],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                InkWell(
                  onTap: () => Navigator.maybePop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 22,
                      color: Color(0xFF0B2A52),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Apa fokus utamamu?',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0B2A52),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Tentukan fokusmu untuk mendapatkan informasi dan panduan sesuai kebutuhanmu.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                    color: const Color(0xFF1E3A5F),
                  ),
                ),
                const SizedBox(height: 32),

                // Daftar Kartu Mode
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      ModeCard(
                        title: 'Program Kehamilan',
                        subtitle: 'Kenali masa subur & tingkatkan peluang',
                        illustrationType: ModeIllustrationType.love,
                        gradientColors: const [
                          Color(0xFFFF7EB6),
                          Color(0xFFFFA8D2),
                          Color(0xFFFFD6EA),
                        ],
                        glowColor: const Color(0xFFFFF0F7),
                        accentTextColor: const Color(0xFFC92A6D),
                        isSelected: selected == AppMode.promil,
                        isAnySelected: isAnySelected,
                        onTap: () => _selectAndNavigate(AppMode.promil),
                      ),
                      const SizedBox(height: 16),
                      ModeCard(
                        title: 'Siklus Menstruasi',
                        subtitle: 'Pantau siklus, pola tubuh, & gejala bulanan',
                        illustrationType: ModeIllustrationType.moon,
                        gradientColors: const [
                          Color(0xFF6C7BFF),
                          Color(0xFF93A5FF),
                          Color(0xFFD0D9FF),
                        ],
                        glowColor: const Color(0xFFF0F3FF),
                        accentTextColor: const Color(0xFF3A49B8),
                        isSelected: selected == AppMode.menstruasi,
                        isAnySelected: isAnySelected,
                        onTap: () => _selectAndNavigate(AppMode.menstruasi),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
