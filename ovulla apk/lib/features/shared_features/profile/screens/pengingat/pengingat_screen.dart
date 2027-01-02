import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/models/reminder_settings.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

/// Pengelompokan dan ikon tiap pengingat. Judul, jam, dan nilai awalnya
/// ada di ReminderSettings.defaults().
class _ReminderGroup {
  final String title;
  final Map<String, IconData> icons;

  const _ReminderGroup(this.title, this.icons);
}

const List<_ReminderGroup> _groups = [
  _ReminderGroup('SIKLUS HAID', {
    'haid_mendatang': Icons.water_drop_outlined,
    'catat_haid': Icons.edit_calendar_outlined,
    'masa_subur': Icons.local_florist_outlined,
  }),
  _ReminderGroup('PROMIL', {
    'tes_lh': Icons.science_outlined,
    'jadwal_berhubungan': Icons.favorite_border_rounded,
    'tes_hcg': Icons.pregnant_woman_outlined,
  }),
  _ReminderGroup('KESEHATAN', {
    'screening_rutin': Icons.fact_check_outlined,
    'jadwal_konsultasi': Icons.medical_services_outlined,
  }),
];

class PengingatScreen extends StatefulWidget {
  final ReminderSettings initialSettings;

  const PengingatScreen({super.key, required this.initialSettings});

  @override
  State<PengingatScreen> createState() => _PengingatScreenState();
}

class _PengingatScreenState extends State<PengingatScreen> {
  late List<ReminderNotificationItem> _entries;

  @override
  void initState() {
    super.initState();
    final saved = {
      for (final item in widget.initialSettings.items) item.id: item.isEnabled,
    };
    // Id dari versi lama, supaya pilihan user yang sudah ada tidak hilang
    const oldIds = {
      'haid_mendatang': 'pengingat_mens',
      'screening_rutin': 'jadwal_pencegahan',
    };

    _entries = ReminderSettings.defaults(
      masterEnabled: widget.initialSettings.anyEnabled,
    )
        .items
        .map(
          (e) => e.copyWith(isEnabled: saved[e.id] ?? saved[oldIds[e.id]]),
        )
        .toList();
  }

  ReminderSettings _toReminderSettings() => ReminderSettings(items: _entries);

  void _setAll(bool value) {
    setState(() {
      _entries = _entries.map((e) => e.copyWith(isEnabled: value)).toList();
    });
  }

  void _toggleEntry(String id, bool value) {
    setState(() {
      _entries = _entries
          .map((e) => e.id == id ? e.copyWith(isEnabled: value) : e)
          .toList();
    });
  }

  void _saveAndClose() {
    Navigator.pop(context, _toReminderSettings());
  }

  Widget _buildGroup(_ReminderGroup group) {
    final items =
        _entries.where((e) => group.icons.containsKey(e.id)).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCE7F7)),
      ),
      child: Column(
        children: List.generate(items.length, (i) {
          final item = items[i];
          final isLast = i == items.length - 1;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: ProfilePalette.pageBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        group.icons[item.id],
                        size: 20,
                        color: ProfilePalette.navyCard,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: GoogleFonts.plusJakartaSans(
                              color: ProfilePalette.navyCard,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.subtitle} • ${item.timeLabel}',
                            style: GoogleFonts.plusJakartaSans(
                              color: ProfilePalette.navyCard.withValues(
                                alpha: 0.62,
                              ),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Switch(
                      value: item.isEnabled,
                      onChanged: (val) => _toggleEntry(item.id, val),
                      activeThumbColor: Colors.white,
                      activeTrackColor: ProfilePalette.pinkAccent,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFFD6E2F2),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: Color(0xFFE6EEF9),
                ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allEnabled = _entries.every((e) => e.isEnabled);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _saveAndClose();
      },
      child: Scaffold(
        backgroundColor: ProfilePalette.pageBg,
        appBar: AppBar(
          backgroundColor: ProfilePalette.pageBg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: _saveAndClose,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18,
              color: ProfilePalette.navyCard,
            ),
          ),
          title: Text(
            'Pengingat & Notifikasi',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: ProfilePalette.navyCard,
            ),
          ),
        ),
        body: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // Master toggle semua notifikasi (card putih)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFDCE7F7)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: ProfilePalette.pinkAccent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: ProfilePalette.pinkAccent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Semua Notifikasi',
                          style: GoogleFonts.plusJakartaSans(
                            color: ProfilePalette.navyCard,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          allEnabled
                              ? 'Seluruh pengingat aktif'
                              : 'Aktifkan atau matikan sekaligus',
                          style: GoogleFonts.plusJakartaSans(
                            color: ProfilePalette.navyCard.withValues(
                              alpha: 0.62,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: allEnabled,
                    onChanged: _setAll,
                    activeThumbColor: Colors.white,
                    activeTrackColor: ProfilePalette.pinkAccent,
                    inactiveThumbColor: Colors.white,
                    inactiveTrackColor: const Color(0xFFD6E2F2),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            for (final group in _groups) ...[
              Text(
                group.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: ProfilePalette.navyCard.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 10),
              _buildGroup(group),
              const SizedBox(height: 18),
            ],
            const SizedBox(height: 6),
            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _saveAndClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProfilePalette.pinkAccent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Simpan Pengaturan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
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