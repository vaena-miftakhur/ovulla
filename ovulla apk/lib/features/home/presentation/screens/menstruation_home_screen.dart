import 'package:flutter/material.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/chatbot/ovulla_chatbot.dart';
import 'package:ovulla/features/home/presentation/widgets/cycle_hero_header.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/detail_cycle_analysis.dart';
import 'package:ovulla/features/menstruation/cycle_analysis/my_cycle_home_section.dart';
import 'package:ovulla/features/menstruation/my_cycle/my_cycle_home_section.dart';
import 'package:ovulla/features/shared_features/articles/screens/article_list_screen.dart';

class MenstruationHomeScreen extends StatefulWidget {
  final Map<String, dynamic>? questionnaireData;
  final VoidCallback? onStartSymptomTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onFertilityTap;
  final VoidCallback? onStretchingTap;
  final VoidCallback? onMealMenuTap;
  final String mascotAssetPath;

  const MenstruationHomeScreen({
    super.key,
    this.questionnaireData,
    this.onStartSymptomTap,
    this.onNotificationTap,
    this.onFertilityTap,
    this.onStretchingTap,
    this.onMealMenuTap,
    this.mascotAssetPath = 'assets/image/ovulla_mascot.png',
  });

  static const Color _topGradDeep = Color(0xFF3E75B2);
  static const Color _sheetIceBlue = Color(0xFFF3F8FF);

  @override
  State<MenstruationHomeScreen> createState() => _MenstruationHomeScreenState();
}

class _MenstruationHomeScreenState extends State<MenstruationHomeScreen> {
  void _openAnalysisDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CycleHistoryAnalysisScreen(
          questionnaireData: widget.questionnaireData,
        ),
      ),
    );
  }

  void _openArticleDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ArtikelPage(mode: AppMode.menstruasi),
      ),
    );
  }

  void _openChatbot(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OvullaChatbotScreen(
          mascotWidget: OvullaMascotAvatar(
            size: 38,
            assetPath: widget.mascotAssetPath,
          ),
        ),
      ),
    );
  }

    @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Stack(
      children: [
        ColoredBox(
          color: MenstruationHomeScreen._sheetIceBlue,
          child: ScrollConfiguration(
            // matikan efek melar/glow saat mentok
            behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
            child: SingleChildScrollView(
              // berhenti pas di ujung, tidak memantul
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CycleHeroHeader(
                    mode: AppMode.menstruasi,
                    questionnaireData: widget.questionnaireData,
                    onFertilityTap: widget.onFertilityTap,
                    onNotificationTap: widget.onNotificationTap,
                  ),
                  Transform.translate(
                    offset: const Offset(0, -30),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: MenstruationHomeScreen._sheetIceBlue,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(30),
                          topRight: Radius.circular(30),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: MenstruationHomeScreen._topGradDeep
                                .withValues(alpha: 0.12),
                            blurRadius: 20,
                            offset: const Offset(0, -4),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 24, 18, 82),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            MyCycleHomeSection(
                              questionnaireData: widget.questionnaireData,
                            ),
                            const SizedBox(height: 10),
                            CycleHistoryAnalysisInviteCard(
                              questionnaireData: widget.questionnaireData,
                            ),
                            const SizedBox(height: 18),
                            const WawasanUntukAndaCard(
                              mode: AppMode.menstruasi,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          right: 18,
          bottom: 20 + bottomInset,
          child: OvullaFloatingMascot(
            assetPath: widget.mascotAssetPath,
            onTap: () => _openChatbot(context),
          ),
        ),
      ],
    );
  }
}