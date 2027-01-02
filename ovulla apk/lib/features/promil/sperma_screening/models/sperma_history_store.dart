import 'package:flutter/foundation.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_screening_result.dart';

/// Satu hasil skrining sperma yang disimpan user.
class SpermaHistoryEntry {
  final String id;
  final DateTime date;
  final String status;
  final String summary;
  final double? confidencePercent;

  /// Data lengkap supaya halaman detail sama persis dengan halaman hasil.
  final SpermaScreeningResult? result;
  final Map<String, double> inputs;

  const SpermaHistoryEntry({
    required this.id,
    required this.date,
    required this.status,
    required this.summary,
    this.confidencePercent,
    this.result,
    this.inputs = const {},
  });
}

/// Penghubung antara halaman hasil skrining dan halaman riwayat.
/// Tersimpan selama aplikasi terbuka.
class SpermaHistoryStore {
  static final ValueNotifier<List<SpermaHistoryEntry>> entries =
      ValueNotifier<List<SpermaHistoryEntry>>(const []);

  /// Menyimpan di urutan teratas. Id yang sama tidak digandakan.
  static void add(SpermaHistoryEntry entry) {
    entries.value = [
      entry,
      ...entries.value.where((e) => e.id != entry.id),
    ];
  }
}