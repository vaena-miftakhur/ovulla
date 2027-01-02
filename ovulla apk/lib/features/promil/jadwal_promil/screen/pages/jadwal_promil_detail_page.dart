import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/promil/jadwal_promil/model/jadwal_promil_models.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/promil_hcg_tab.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/promil_intercourse_tab.dart';
import 'package:ovulla/features/promil/jadwal_promil/screen/widgets/promil_ovulation_tab.dart';

class JadwalPromilDetailPage extends StatefulWidget {
  final PromilScheduleData schedule;
  final int initialTabIndex;

  const JadwalPromilDetailPage({
    super.key,
    required this.schedule,
    this.initialTabIndex = 0,
  });

  @override
  State<JadwalPromilDetailPage> createState() => _JadwalPromilDetailPageState();
}

class _JadwalPromilDetailPageState extends State<JadwalPromilDetailPage> {
  static const Color _navy = Color(0xFF0B1E3B);
  static const Color _sheetBg = Color(0xFFF3F8FF);

  late int _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex.clamp(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _sheetBg,
      appBar: AppBar(
        backgroundColor: _sheetBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: _navy,
        title: Text(
          'Jadwal Promil',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _navy,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD6E2F0)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _PromilTabButton(
                      label: 'Berhubungan',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                  ),
                  Expanded(
                    child: _PromilTabButton(
                      label: 'Tes Ovulasi',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ),
                  Expanded(
                    child: _PromilTabButton(
                      label: 'Tes hCG',
                      selected: _selectedTab == 2,
                      onTap: () => setState(() => _selectedTab = 2),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                PromilIntercourseTab(schedule: widget.schedule),
                PromilOvulationTab(schedule: widget.schedule),
                PromilHcgTab(schedule: widget.schedule),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromilTabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PromilTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF0B1E3B) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF3E5879),
          ),
        ),
      ),
    );
  }
}