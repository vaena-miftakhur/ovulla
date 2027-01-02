import 'package:ovulla/core/data/ovulla_mock_data.dart';
import 'package:ovulla/core/data/ovulla_schema.dart';
import 'package:ovulla/core/enums/app_mode.dart';

class UserProfileData {
  final String id;
  final String name;
  final String email;
  final String noTelepon;
  final DateTime? birthDate;
  final AppMode mode;
  final int cycleLength;
  final int periodDuration;
  final DateTime lastPeriodDate;
  final String polaSiklus;
  final String status;
  final String? bidanId;
  final bool notificationsEnabled;

  const UserProfileData({
    this.id = OvullaMockData.activeUserId,
    required this.name,
    required this.email,
    this.noTelepon = OvullaMockData.activeUserPhone,
    this.birthDate,
    required this.mode,
    required this.cycleLength,
    required this.periodDuration,
    required this.lastPeriodDate,
    this.polaSiklus = 'Teratur',
    this.status = 'Aktif',
    this.bidanId = OvullaMockData.activeBidanId,
    this.notificationsEnabled = true,
  });

  UserProfileData copyWith({
    String? id,
    String? name,
    String? email,
    String? noTelepon,
    DateTime? birthDate,
    AppMode? mode,
    int? cycleLength,
    int? periodDuration,
    DateTime? lastPeriodDate,
    String? polaSiklus,
    String? status,
    String? bidanId,
    bool? notificationsEnabled,
  }) {
    return UserProfileData(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      noTelepon: noTelepon ?? this.noTelepon,
      birthDate: birthDate ?? this.birthDate,
      mode: mode ?? this.mode,
      cycleLength: cycleLength ?? this.cycleLength,
      periodDuration: periodDuration ?? this.periodDuration,
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      polaSiklus: polaSiklus ?? this.polaSiklus,
      status: status ?? this.status,
      bidanId: bidanId ?? this.bidanId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  /// Format JSON standar sesuai `shared/ovulla_seed_data.json` (siap kirim ke backend).
  Map<String, dynamic> toJson() {
    final usia = birthDate != null
        ? (DateTime.now().year - birthDate!.year)
        : 24;
    return {
      'id': id,
      'nama': name,
      'email': email,
      'no_telepon': noTelepon,
      'tanggal_lahir': birthDate != null ? formatIsoDate(birthDate!) : '2002-05-14',
      'usia': usia,
      'mode_aktif': mode.apiValue,
      'panjang_siklus': cycleLength,
      'durasi_haid': periodDuration,
      'tanggal_haid_terakhir': formatIsoDate(lastPeriodDate),
      'pola_siklus': polaSiklus,
      'status': status,
      'bidan_id': bidanId,
      'notifikasi_aktif': notificationsEnabled,
    };
  }

  Map<String, dynamic> toQuestionnaireMap(Map<String, dynamic>? existing) {
    return {
      ...?existing,
      'id': id,
      'nama': name,
      'email': email,
      'mode': mode,
      'mode_aktif': mode.apiValue,
      'cycleLength': cycleLength,
      'panjang_siklus': cycleLength,
      'periodDuration': periodDuration,
      'durasi_haid': periodDuration,
      'lastPeriodDate': lastPeriodDate,
      'tanggal_haid_terakhir': formatIsoDate(lastPeriodDate),
    };
  }

  factory UserProfileData.fromContext({
    Map<String, dynamic>? questionnaireData,
    AppMode fallbackMode = AppMode.menstruasi,
  }) {
    final now = DateTime.now();
    final rawDate = questionnaireData?['lastPeriodDate'] ??
        questionnaireData?['tanggal_haid_terakhir'];
    final DateTime lastPeriod;
    if (rawDate is DateTime) {
      lastPeriod = DateTime(rawDate.year, rawDate.month, rawDate.day);
    } else if (rawDate is String && DateTime.tryParse(rawDate) != null) {
      final parsed = DateTime.parse(rawDate);
      lastPeriod = DateTime(parsed.year, parsed.month, parsed.day);
    } else {
      lastPeriod = DateTime(now.year, now.month, now.day);
    }

    final rawBirth = questionnaireData?['birthDate'] ??
        questionnaireData?['tanggal_lahir'];
    final DateTime? birthDate = rawBirth is DateTime
        ? rawBirth
        : (rawBirth is String ? DateTime.tryParse(rawBirth) : null);

    final rawCycle = questionnaireData?['cycleLength'] ??
        questionnaireData?['panjang_siklus'];
    int cycleLen = 28;
    if (rawCycle is int && rawCycle > 0) {
      cycleLen = rawCycle;
    } else if (rawCycle != null) {
      final s = rawCycle.toString();
      if (s.contains('21')) cycleLen = 21;
      if (s.contains('35')) cycleLen = 35;
    }

    final rawPeriod = questionnaireData?['periodDuration'] ??
        questionnaireData?['durasi_haid'];
    int periodLen = 5;
    if (rawPeriod is int && rawPeriod > 0) {
      periodLen = rawPeriod;
    } else if (rawPeriod != null) {
      final s = rawPeriod.toString();
      if (s.contains('1-2')) periodLen = 2;
      if (s.contains('3-5')) periodLen = 4;
      if (s.contains('6-7') || s.contains('7')) periodLen = 7;
    }

    final rawMode =
        questionnaireData?['mode'] ?? questionnaireData?['mode_aktif'];
    final mode = rawMode is AppMode
        ? rawMode
        : AppMode.fromApiValue(
            rawMode?.toString(),
            fallback: fallbackMode,
          );

    final rawName =
        questionnaireData?['nama'] ?? questionnaireData?['name'];
    final rawEmail = questionnaireData?['email'];

    return UserProfileData(
      id: questionnaireData?['id']?.toString().trim().isNotEmpty == true
          ? questionnaireData!['id'].toString().trim()
          : OvullaMockData.activeUserId,
      name: rawName?.toString().trim().isNotEmpty == true
          ? rawName.toString().trim()
          : OvullaMockData.activeUserName,
      email: rawEmail?.toString().trim().isNotEmpty == true
          ? rawEmail.toString().trim()
          : OvullaMockData.activeUserEmail,
      noTelepon: questionnaireData?['no_telepon']?.toString() ??
          OvullaMockData.activeUserPhone,
      birthDate: birthDate,
      mode: mode,
      cycleLength: cycleLen,
      periodDuration: periodLen,
      lastPeriodDate: lastPeriod,
      polaSiklus: questionnaireData?['pola_siklus']?.toString() ??
          ((cycleLen < 21 || cycleLen > 35) ? 'Tidak Teratur' : 'Teratur'),
      status: questionnaireData?['status']?.toString() ?? 'Aktif',
      bidanId: questionnaireData?['bidan_id']?.toString() ??
          OvullaMockData.activeBidanId,
    );
  }
}