import 'package:flutter/material.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/home/presentation/screens/contraception_home_screen.dart';
import 'package:ovulla/features/home/presentation/screens/menstruation_home_screen.dart';
import 'package:ovulla/features/home/presentation/screens/promil_home_screen.dart';
import 'package:ovulla/features/main_shell/presentation/widgets/bottom_nav.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/screens/berbagi_cerita_screen.dart';
import 'package:ovulla/features/shared_features/calendar/screens/calendar_screen.dart';
import 'package:ovulla/features/shared_features/profile/models/user_profile_data.dart';
import 'package:ovulla/features/shared_features/profile/screens/profile_screen.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class MainShellScreen extends StatefulWidget {
  final Map<String, dynamic>? questionnaireData;

  const MainShellScreen({super.key, this.questionnaireData});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _activeData;
  AppMode? _overrideMode;

  @override
  void initState() {
    super.initState();
    _activeData = widget.questionnaireData == null
        ? null
        : Map<String, dynamic>.from(widget.questionnaireData!);
  }

  Widget _buildHomeByMode(AppMode mode, Map<String, dynamic>? data) {
    switch (mode) {
      case AppMode.menstruasi:
        return MenstruationHomeScreen(questionnaireData: data);
      case AppMode.promil:
        return PromilHomeScreen(questionnaireData: data);
      case AppMode.pencegahan:
        return PencegahanHomeScreen(questionnaireData: data);
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.settings;
    final args = route?.arguments;
    final baseData =
        _activeData ??
        widget.questionnaireData ??
        (args is Map<String, dynamic> ? args : CycleDataStore.data.value);

    // mode ditentukan dari route: /home-promil atau /home-siklus
    final AppMode mode =
        _overrideMode ??
        (route?.name == '/home-promil' ? AppMode.promil : AppMode.menstruasi);

      debugPrint('route: ${route?.name}, mode: $mode');
    final initialProfile = UserProfileData.fromContext(
      questionnaireData: baseData,
      fallbackMode: mode,
    ).copyWith(mode: mode);

    final List<Widget> pages = [
      _buildHomeByMode(mode, baseData),
      CalendarScreen(
        questionnaireData: baseData,
        onCycleDataUpdated: (updatedMap) {
          setState(() {
            _activeData = updatedMap;
          });
        },
      ),
      const BerbagiCeritaScreen(),
      ProfileScreen(
        initialProfile: initialProfile,
        onProfileChanged: (updatedProfile) {
          final mergedMap = updatedProfile.toQuestionnaireMap(baseData)
            ..['name'] = updatedProfile.name
            ..['email'] = updatedProfile.email
            ..['notificationsEnabled'] = updatedProfile.notificationsEnabled;

          setState(() {
            _overrideMode = updatedProfile.mode;
            _activeData = mergedMap;
          });
        },
      ),
    ];

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.white,
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: OvullaBottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
