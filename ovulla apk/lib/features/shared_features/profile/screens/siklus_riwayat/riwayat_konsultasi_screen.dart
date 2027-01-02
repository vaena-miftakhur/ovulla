import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/data/ovulla_mock_data.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class _ConsultationSession {
  final String id;
  final String doctor;
  final String topic;
  final DateTime date;
  final String dateLabel;
  final String status;

  const _ConsultationSession({
    required this.id,
    required this.doctor,
    required this.topic,
    required this.date,
    required this.dateLabel,
    required this.status,
  });
}

class RiwayatKonsultasiScreen extends StatefulWidget {
  const RiwayatKonsultasiScreen({super.key});

  @override
  State<RiwayatKonsultasiScreen> createState() =>
      _RiwayatKonsultasiScreenState();
}

class _RiwayatKonsultasiScreenState extends State<RiwayatKonsultasiScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  int? _selectedMonth; // null = semua bulan
  int? _selectedYear; // null = semua tahun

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

  static final List<_ConsultationSession> _sessions = OvullaMockData.konsultasi
      .map(
        (k) => _ConsultationSession(
          id: k.id,
          doctor: k.namaBidan,
          topic: k.topik,
          date: k.tanggal,
          dateLabel: k.tanggalLabel,
          status: k.status,
        ),
      )
      .toList();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<int> get _availableYears {
    final years = _sessions.map((s) => s.date.year).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    return years;
  }

  List<_ConsultationSession> get _filteredSessions {
    final q = _searchQuery.trim().toLowerCase();
    return _sessions.where((item) {
      final matchesMonth =
          _selectedMonth == null || item.date.month == _selectedMonth;
      final matchesYear =
          _selectedYear == null || item.date.year == _selectedYear;
      final matchesQuery = q.isEmpty ||
          item.doctor.toLowerCase().contains(q) ||
          item.topic.toLowerCase().contains(q) ||
          item.dateLabel.toLowerCase().contains(q);
      return matchesMonth && matchesYear && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredSessions;

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Riwayat Konsultasi',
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
          // Search bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDCE7F7)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ProfilePalette.navyCard,
              ),
              decoration: InputDecoration(
                hintText: 'Cari dokter atau topik konsultasi...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: ProfilePalette.navyCard.withValues(alpha: 0.45),
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: ProfilePalette.navyCard.withValues(alpha: 0.6),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: ProfilePalette.navyCard.withValues(alpha: 0.55),
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Filter bulan & tahun
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDCE7F7)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: ProfilePalette.navyCard,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int?>(
                      value: _selectedMonth,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: ProfilePalette.navyCard,
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Semua Bulan'),
                        ),
                        ...List.generate(12, (idx) {
                          final m = idx + 1;
                          return DropdownMenuItem<int?>(
                            value: m,
                            child: Text(_monthNames[idx]),
                          );
                        }),
                      ],
                      onChanged: (v) => setState(() => _selectedMonth = v),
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
                  child: DropdownButton<int?>(
                    value: _selectedYear,
                    dropdownColor: Colors.white,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: ProfilePalette.pinkAccent,
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua Tahun'),
                      ),
                      ..._availableYears.map(
                        (y) => DropdownMenuItem<int?>(
                          value: y,
                          child: Text('$y'),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedYear = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFDCE7F7)),
              ),
              child: Text(
                'Tidak ada riwayat konsultasi yang cocok dengan filter.',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: ProfilePalette.navyCard.withValues(alpha: 0.65),
                ),
              ),
            )
          else
            ...List.generate(filtered.length, (index) {
              final item = filtered[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == filtered.length - 1 ? 0 : 12,
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFDCE7F7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.doctor,
                        style: GoogleFonts.plusJakartaSans(
                          color: ProfilePalette.pinkAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.topic,
                        style: GoogleFonts.plusJakartaSans(
                          color: ProfilePalette.navyCard,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.dateLabel,
                        style: GoogleFonts.plusJakartaSans(
                          color: ProfilePalette.navyCard.withValues(alpha: 0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}