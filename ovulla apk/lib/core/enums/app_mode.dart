enum AppMode {
  menstruasi,
  promil,
  pencegahan;

  static AppMode fromApiValue(
    String? raw, {
    AppMode fallback = AppMode.menstruasi,
  }) {
    return appModeFromApiValue(raw, fallback: fallback);
  }
}

AppMode appModeFromApiValue(
  String? raw, {
  AppMode fallback = AppMode.menstruasi,
}) {
  final normalized = (raw ?? '').trim().toLowerCase();
  switch (normalized) {
    case 'menstruasi':
      return AppMode.menstruasi;
    case 'promil':
      return AppMode.promil;
    case 'kontrasepsi':
    case 'pencegahan':
      return AppMode.pencegahan;
    default:
      return fallback;
  }
}

extension AppModeApiExtension on AppMode {
  /// Nilai standar API / Admin / Bidan (`menstruasi`, `promil`, `kontrasepsi`).
  String get apiValue {
    switch (this) {
      case AppMode.menstruasi:
        return 'menstruasi';
      case AppMode.promil:
        return 'promil';
      case AppMode.pencegahan:
        return 'kontrasepsi';
    }
  }

  /// Label tampilan konsisten dengan Admin & Bidan.
  String get displayLabel {
    switch (this) {
      case AppMode.menstruasi:
        return 'Menstruasi';
      case AppMode.promil:
        return 'Promil';
      case AppMode.pencegahan:
        return 'Kontrasepsi';
    }
  }
}
