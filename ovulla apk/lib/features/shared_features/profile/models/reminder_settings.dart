class ReminderNotificationItem {
  final String id;
  final String title;
  final String subtitle;
  final String timeLabel;
  final bool isEnabled;

  const ReminderNotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
    required this.isEnabled,
  });

  ReminderNotificationItem copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? timeLabel,
    bool? isEnabled,
  }) {
    return ReminderNotificationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      timeLabel: timeLabel ?? this.timeLabel,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}

class ReminderSettings {
  final List<ReminderNotificationItem> items;

  const ReminderSettings({required this.items});

  bool get anyEnabled => items.any((item) => item.isEnabled);

  /// Pengingat promil sengaja mati dulu; user menyalakan sendiri kalau
  /// memang sedang promil.
  factory ReminderSettings.defaults({bool masterEnabled = true}) {
    return ReminderSettings(
      items: [
        // Siklus haid
        ReminderNotificationItem(
          id: 'haid_mendatang',
          title: 'Haid akan datang',
          subtitle: 'H-2 sebelum perkiraan hari pertama haid',
          timeLabel: '08.00',
          isEnabled: masterEnabled,
        ),
        ReminderNotificationItem(
          id: 'catat_haid',
          title: 'Telat & catat haid',
          subtitle: 'Kalau sudah lewat perkiraan tapi haid belum dicatat',
          timeLabel: '09.00',
          isEnabled: masterEnabled,
        ),
        ReminderNotificationItem(
          id: 'masa_subur',
          title: 'Masa subur & ovulasi',
          subtitle: 'Saat masa subur dimulai dan di hari ovulasi',
          timeLabel: '08.00',
          isEnabled: masterEnabled,
        ),
        // Promil
        ReminderNotificationItem(
          id: 'tes_lh',
          title: 'Tes ovulasi (LH)',
          subtitle: 'Mulai hari pertama masa subur',
          timeLabel: '10.00',
          isEnabled: false,
        ),
        ReminderNotificationItem(
          id: 'jadwal_berhubungan',
          title: 'Waktu terbaik promil',
          subtitle: 'Pengingat di hari-hari masa subur',
          timeLabel: '19.00',
          isEnabled: false,
        ),
        ReminderNotificationItem(
          id: 'tes_hcg',
          title: 'Tes kehamilan (hCG)',
          subtitle: 'Mulai tanggal perkiraan haid berikutnya',
          timeLabel: '06.00',
          isEnabled: false,
        ),
        // Kesehatan
        ReminderNotificationItem(
          id: 'screening_rutin',
          title: 'Skrining & cek kesuburan',
          subtitle: 'Cek ulang bulanan PCOS dan skrining sperma pasangan',
          timeLabel: '09.00',
          isEnabled: false,
        ),
        ReminderNotificationItem(
          id: 'jadwal_konsultasi',
          title: 'Konsultasi dokter',
          subtitle: 'Sebelum jadwal konsultasi',
          timeLabel: 'H-1',
          isEnabled: masterEnabled,
        ),
      ],
    );
  }

  ReminderSettings toggleItem(String id, bool value) {
    return ReminderSettings(
      items: items
          .map((item) => item.id == id ? item.copyWith(isEnabled: value) : item)
          .toList(),
    );
  }

  ReminderSettings setAll(bool value) {
    return ReminderSettings(
      items: items.map((item) => item.copyWith(isEnabled: value)).toList(),
    );
  }
}