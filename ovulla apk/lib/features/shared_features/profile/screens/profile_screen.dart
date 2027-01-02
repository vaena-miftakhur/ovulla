import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/models/profile_models.dart';
import 'package:ovulla/features/shared_features/profile/models/reminder_settings.dart';
import 'package:ovulla/features/shared_features/profile/models/user_profile_data.dart';
import 'package:ovulla/features/shared_features/profile/screens/akun/data_akun_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/akun/ganti_kata_sandi_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/akun/hapus_akun_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/bantuan/masukan_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/bantuan/pusat_bantuan_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/bantuan/tentang_ovulla_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/pengingat/pengingat_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/siklus_riwayat/catatan_bidan_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/siklus_riwayat/pengaturan_menstruasi_screen.dart';
import 'package:ovulla/features/shared_features/profile/screens/siklus_riwayat/riwayat_screening_screen.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';
import 'package:ovulla/features/shared_features/profile/widgets/logout_button_widget.dart';
import 'package:ovulla/features/shared_features/profile/widgets/menu_section_card.dart';
import 'package:ovulla/features/shared_features/profile/widgets/pilih_mode.dart';
import 'package:ovulla/features/shared_features/profile/widgets/profile_header_widget.dart';
import 'package:ovulla/features/shared_features/profile/widgets/reminder_section_widget.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';
import 'package:ovulla/core/services/auth_storage.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_history_store.dart';

class ProfileScreen extends StatefulWidget {
  final UserProfileData initialProfile;
  final ValueChanged<UserProfileData>? onProfileChanged;
  final VoidCallback? onLogout;

  const ProfileScreen({
    super.key,
    required this.initialProfile,
    this.onProfileChanged,
    this.onLogout,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserProfileData _profile;
  late ReminderSettings _reminderSettings;

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _reminderSettings = ReminderSettings.defaults(
      masterEnabled: _profile.notificationsEnabled,
    );
    _loadProfile();
  }

  final _modeRepository = ModeRepository();

  // ambil nama & email asli dari database
  Future<void> _loadProfile() async {
    try {
      final res = await _modeRepository.fetchMyProfile();
      final data = res['data'] ?? res;
      final user = data['user'] ?? data;
      if (!mounted) return;
      _updateProfile(
        _profile.copyWith(
          name: user['nama'],
          email: user['email'],
          mode: '${user['mode']?['id'] ?? user['mode_id']}' == '1'
              ? AppMode.promil
              : AppMode.menstruasi,
        ),
      );
    } catch (e) {
      debugPrint('Gagal memuat profil: $e');
    }
  }

  Future<void> _gantiMode(AppMode mode) async {
    if (mode == _profile.mode || mode == AppMode.pencegahan) return;
    try {
      await _modeRepository.selectUserMode(
        mode,
        modeId: mode == AppMode.promil ? 1 : 3,
      );

      final data = <String, dynamic>{
        ...?CycleDataStore.data.value,
        'mode': mode,
        'mode_aktif': mode.apiValue,
      };
      CycleDataStore.data.value = data;

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
        mode == AppMode.promil ? '/home-promil' : '/home-siklus',
        (route) => false,
        arguments: data,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _logout() async {
    await AuthStorage().clear(); // hapus token
    CycleDataStore.data.value = {}; // hapus data siklus
    SpermaHistoryStore.entries.value = const []; // hapus riwayat di memori
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true)
        .pushNamedAndRemoveUntil('welcome', (route) => false);
  }

  void _updateProfile(UserProfileData updated) {
    setState(() => _profile = updated);
    widget.onProfileChanged?.call(updated);
  }

  Future<void> _openProfileEditor(
    Future<UserProfileData?> Function(UserProfileData current) builder,
  ) async {
    final result = await builder(_profile);
    if (result != null && mounted) {
      _updateProfile(result);
    }
  }

  void _openPage(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final activeReminders = _reminderSettings.items
        .where((item) => item.isEnabled)
        .length;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Profil',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, 8, 20, 36 + 96 + bottomInset),
        children: [
          ProfileHeaderWidget(name: _profile.name, email: _profile.email),
          const SizedBox(height: 24),
          ModeSelectorWidget(
            selectedMode: _profile.mode,
            onChanged: _gantiMode,
          ),
          const SizedBox(height: 20),
          MenuSectionCard(
            sectionTitle: 'Kesehatanku',
            items: [
              ProfileMenuItem(
                id: 'menstruasi',
                title: 'Pengaturan menstruasi',
                icon: Icons.calendar_today_outlined,
                onTap: () => _openProfileEditor(
                  (curr) => Navigator.push<UserProfileData>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PengaturanMenstruasiScreen(profile: curr),
                    ),
                  ),
                ),
              ),
              ProfileMenuItem(
                id: 'screening',
                title: 'Riwayat screening',
                icon: Icons.assignment_outlined,
                onTap: () => _openPage(const RiwayatScreeningScreen()),
              ),
              ProfileMenuItem(
                id: 'catatan_bidan',
                title: 'Catatan bidan',
                icon: Icons.medical_information_outlined,
                onTap: () => _openPage(const CatatanBidanScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          MenuSectionCard(
            sectionTitle: 'Akun',
            items: [
              ProfileMenuItem(
                id: 'data_akun',
                title: 'Data akun',
                icon: Icons.person_outline_rounded,
                onTap: () => _openProfileEditor(
                  (curr) => Navigator.push<UserProfileData>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DataAkunScreen(profile: curr),
                    ),
                  ),
                ),
              ),
              ProfileMenuItem(
                id: 'password',
                title: 'Ganti kata sandi',
                icon: Icons.lock_outline_rounded,
                onTap: () => _openPage(const GantiKataSandiScreen()),
              ),
              ProfileMenuItem(
                id: 'hapus_akun',
                title: 'Hapus akun',
                icon: Icons.delete_outline_rounded,
                isDestructive: true,
                onTap: () => _openPage(const HapusAkunScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ReminderSectionWidget(
            enabled: _profile.notificationsEnabled,
            activeCount: activeReminders,
            totalCount: _reminderSettings.items.length,
            onChanged: (enabled) {
              setState(() {
                _reminderSettings = _reminderSettings.setAll(enabled);
              });
              _updateProfile(_profile.copyWith(notificationsEnabled: enabled));
            },
            onTapDetail: () async {
              final updated = await Navigator.push<ReminderSettings>(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      PengingatScreen(initialSettings: _reminderSettings),
                ),
              );
              if (updated != null && mounted) {
                setState(() => _reminderSettings = updated);
                _updateProfile(
                  _profile.copyWith(notificationsEnabled: updated.anyEnabled),
                );
              }
            },
          ),
          const SizedBox(height: 20),
          MenuSectionCard(
            sectionTitle: 'Bantuan',
            items: [
              ProfileMenuItem(
                id: 'pusat_bantuan',
                title: 'Pusat bantuan',
                icon: Icons.help_outline_rounded,
                onTap: () => _openPage(const PusatBantuanScreen()),
              ),
              ProfileMenuItem(
                id: 'masukan',
                title: 'Masukan',
                icon: Icons.rate_review_outlined,
                onTap: () => _openPage(const MasukanScreen()),
              ),
              ProfileMenuItem(
                id: 'tentang_ovulla',
                title: 'Tentang Ovulla',
                icon: Icons.info_outline_rounded,
                onTap: () => _openPage(const TentangOvullaScreen()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LogoutButtonWidget(
            onLogout: _logout,
          ),
        ],
      ),
    );
  }
}
