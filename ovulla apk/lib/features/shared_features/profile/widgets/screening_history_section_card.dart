import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/sperma_screening/models/sperma_history_store.dart';
import 'package:ovulla/features/promil/sperma_screening/screens/sperma_screening_result_screen.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

enum ScreeningCategory { pcos, kesuburan }

class ScreeningRecord {
  final String id;
  final String userId;
  final ScreeningCategory category;
  final DateTime date;
  final String dateLabel;
  final String status;
  final String summary;
  final String? modelFile;
  final int? skor;
  final int? skorMaks;
  final double? confidencePercent;

  const ScreeningRecord({
    required this.id,
    this.userId = '',
    required this.category,
    required this.date,
    required this.dateLabel,
    required this.status,
    required this.summary,
    this.modelFile,
    this.skor,
    this.skorMaks,
    this.confidencePercent,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'jenis': category == ScreeningCategory.pcos ? 'pcos' : 'kesuburan',
    'model_file': modelFile,
    'label': status,
    'ringkasan': summary,
    'skor': skor,
    'skor_maks': skorMaks,
    'confidence_percent': confidencePercent,
    'tanggal_iso':
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    'tanggal_label': dateLabel,
  };
}

class ScreeningHistoryBody extends StatefulWidget {
  /// Dipertahankan supaya pemanggil lama tidak error. Halaman ini sekarang
  /// selalu menampilkan riwayat tes kesuburan saja.
  final ScreeningCategory category;
  final List<ScreeningRecord> records;
  /// Tidak dipakai lagi: "Lihat detail" sekarang membuka halaman hasil
  /// skrining langsung dari sini. Dibiarkan agar pemanggil lama tidak error.
  final void Function(ScreeningRecord record)? onTapDetail;

  const ScreeningHistoryBody({
    super.key,
    this.category = ScreeningCategory.kesuburan,
    required this.records,
    this.onTapDetail,
  });

  @override
  State<ScreeningHistoryBody> createState() => _ScreeningHistoryBodyState();
}

class _ScreeningHistoryBodyState extends State<ScreeningHistoryBody> {
  late int _selectedMonth;
  late int _selectedYear;

  static const List<String> _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String _dateLabel(DateTime d) =>
      '${d.day} ${_monthNames[d.month - 1]} ${d.year}';

  // Hanya tes kesuburan: hasil yang baru disimpan + data dari pemanggil
  List<ScreeningRecord> get _fertilityRecords {
    final saved = SpermaHistoryStore.entries.value.map(
      (e) => ScreeningRecord(
        id: e.id,
        category: ScreeningCategory.kesuburan,
        date: e.date,
        dateLabel: _dateLabel(e.date),
        status: e.status,
        summary: e.summary,
        confidencePercent: e.confidencePercent,
      ),
    );
    final savedIds = saved.map((r) => r.id).toSet();

    return [
      ...saved,
      ...widget.records.where(
        (r) =>
            r.category == ScreeningCategory.kesuburan &&
            !savedIds.contains(r.id),
      ),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  void initState() {
    super.initState();
    final records = _fertilityRecords;
    final latest = records.isNotEmpty ? records.first.date : DateTime.now();
    _selectedMonth = latest.month;
    _selectedYear = latest.year;
  }

  List<int> get _availableYears {
    final years = _fertilityRecords.map((r) => r.date.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    if (!years.contains(DateTime.now().year)) {
      years.insert(0, DateTime.now().year);
    }
    return years;
  }

  String _bucketFor(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;

    if (diffDays == 0) return 'Hari ini';
    if (diffDays == 1) return 'Kemarin';
    return 'Sebelumnya';
  }

  void _openDetail(ScreeningRecord record) {
    SpermaHistoryEntry? saved;
    for (final entry in SpermaHistoryStore.entries.value) {
      if (entry.id == record.id) {
        saved = entry;
        break;
      }
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SpermaScreeningResultScreen.riwayat(
          result: saved?.result,
          inputs: saved?.inputs ?? const {},
          confidencePercent: record.confidencePercent,
          savedStatus: record.status,
          savedSummary: record.summary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ikut berubah begitu ada hasil baru yang disimpan
    return ValueListenableBuilder<List<SpermaHistoryEntry>>(
      valueListenable: SpermaHistoryStore.entries,
      builder: (context, _, __) => _buildList(context),
    );
  }

  Widget _buildList(BuildContext context) {
    final filtered = _fertilityRecords
        .where(
          (r) =>
              r.date.month == _selectedMonth && r.date.year == _selectedYear,
        )
        .toList();

    final todayItems =
        filtered.where((r) => _bucketFor(r.date) == 'Hari ini').toList();
    final yesterdayItems =
        filtered.where((r) => _bucketFor(r.date) == 'Kemarin').toList();
    final earlierItems =
        filtered.where((r) => _bucketFor(r.date) == 'Sebelumnya').toList();

    // Gabungkan "Hari ini" dan "Kemarin" ke dalam satu card putih sesuai permintaan
    final recentCombined = [...todayItems, ...yesterdayItems];

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        // Card filter bulan & tahun
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCE7F7)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.filter_list_rounded,
                size: 20,
                color: ProfilePalette.navyCard,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _selectedMonth,
                    isExpanded: true,
                    dropdownColor: Colors.white,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: ProfilePalette.navyCard,
                    ),
                    items: List.generate(12, (idx) {
                      final m = idx + 1;
                      return DropdownMenuItem(
                        value: m,
                        child: Text(_monthNames[idx]),
                      );
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedMonth = v);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                height: 24,
                width: 1,
                color: const Color(0xFFE6EEF9),
              ),
              const SizedBox(width: 10),
              DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedYear,
                  dropdownColor: Colors.white,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: ProfilePalette.pinkAccent,
                  ),
                  items: _availableYears
                      .map(
                        (y) => DropdownMenuItem(value: y, child: Text('$y')),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedYear = v);
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        if (filtered.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDCE7F7)),
            ),
            child: Text(
              'Belum ada riwayat tes kesuburan pada ${_monthNames[_selectedMonth - 1]} $_selectedYear.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: ProfilePalette.navyCard.withValues(alpha: 0.7),
              ),
            ),
          )
        else ...[
          if (recentCombined.isNotEmpty) ...[
            Text(
              'HARI INI & KEMARIN',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: ProfilePalette.navyCard.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 8),
            _WhiteHistoryCard(
              records: recentCombined,
              onTapDetail: _openDetail,
            ),
          ],
          if (earlierItems.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'RIWAYAT LAINNYA',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: ProfilePalette.navyCard.withValues(alpha: 0.72),
              ),
            ),
            const SizedBox(height: 8),
            _WhiteHistoryCard(
              records: earlierItems,
              onTapDetail: _openDetail,
            ),
          ],
        ],
      ],
    );
  }
}

class _WhiteHistoryCard extends StatelessWidget {
  final List<ScreeningRecord> records;
  final void Function(ScreeningRecord record) onTapDetail;

  const _WhiteHistoryCard({
    required this.records,
    required this.onTapDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCE7F7)),
      ),
      child: Column(
        children: List.generate(records.length, (index) {
          final item = records[index];
          final isLast = index == records.length - 1;

          return Column(
            children: [
              InkWell(
                onTap: () => onTapDetail(item),
                borderRadius: BorderRadius.vertical(
                  top: index == 0 ? const Radius.circular(22) : Radius.zero,
                  bottom: isLast ? const Radius.circular(22) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Tanggal (agak kecil, tetap jelas)
                      Text(
                        item.dateLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ProfilePalette.navyCard.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // 2. Status hasil (agak besar & bold)
                      Text(
                        item.status,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: ProfilePalette.navyCard,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // 3. Lihat detail
                      Row(
                        children: [
                          Text(
                            'Lihat detail',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ProfilePalette.pinkAccent,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: ProfilePalette.pinkAccent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                const Divider(
                  height: 1,
                  thickness: 1,
                  indent: 18,
                  endIndent: 18,
                  color: Color(0xFFE6EEF9),
                ),
            ],
          );
        }),
      ),
    );
  }
}