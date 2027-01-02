import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/models/user_profile_data.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';
import 'package:ovulla/features/auth/data/questionnaire_repository.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class PengaturanMenstruasiScreen extends StatefulWidget {
  final UserProfileData profile;

  const PengaturanMenstruasiScreen({super.key, required this.profile});

  @override
  State<PengaturanMenstruasiScreen> createState() =>
      _PengaturanMenstruasiScreenState();
}

class _PengaturanMenstruasiScreenState
    extends State<PengaturanMenstruasiScreen> {
  late int _cycleLength;
  late int _periodDuration;

  @override
  void initState() {
    super.initState();
    final data = CycleDataStore.data.value;
    _cycleLength = ((data?['cycleLength'] ?? 28) as int).clamp(1, 35);
    _periodDuration = ((data?['periodDuration'] ?? 5) as int).clamp(1, 14);
  }

  Future<void> _pickNumber({
    required String dialogTitle,
    required int maxValue,
    required int currentValue,
    required ValueChanged<int> onSelected,
  }) async {
    int tempValue = currentValue.clamp(1, maxValue);

    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dialogTitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ProfilePalette.navyCard,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 170,
                  child: CupertinoPicker(
                    scrollController: FixedExtentScrollController(
                      initialItem: tempValue - 1,
                    ),
                    itemExtent: 42,
                    selectionOverlay: Container(
                      decoration: BoxDecoration(
                        color: ProfilePalette.pinkAccent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.symmetric(
                          horizontal: BorderSide(
                            color: ProfilePalette.pinkAccent.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                      ),
                    ),
                    onSelectedItemChanged: (index) {
                      tempValue = index + 1;
                    },
                    children: List.generate(maxValue, (index) {
                      final day = index + 1;
                      return Center(
                        child: Text(
                          '$day hari',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ProfilePalette.navyCard,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.plusJakartaSans(
                            color: ProfilePalette.navyCard.withValues(
                              alpha: 0.65,
                            ),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, tempValue),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ProfilePalette.pinkAccent,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        child: Text(
                          'Pilih',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Pengaturan Menstruasi',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          _CyclePickerCard(
            question: 'Berapa panjang siklus menstruasi kamu?',
            label: 'Panjang Siklus',
            valueText: '$_cycleLength hari',
            icon: Icons.sync_rounded,
            onTap: () => _pickNumber(
              dialogTitle: 'Pilih Panjang Siklus',
              maxValue: 35,
              currentValue: _cycleLength,
              onSelected: (val) => setState(() => _cycleLength = val),
            ),
          ),
          const SizedBox(height: 20),
          _CyclePickerCard(
            question: 'Berapa lama durasi menstruasi?',
            label: 'Durasi Menstruasi',
            valueText: '$_periodDuration hari',
            icon: Icons.water_drop_outlined,
            onTap: () => _pickNumber(
              dialogTitle: 'Pilih Durasi Menstruasi',
              maxValue: 14,
              currentValue: _periodDuration,
              onSelected: (val) => setState(() => _periodDuration = val),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: () async {
                try {
                  await QuestionnaireRepository()
                      .updateSiklus(_cycleLength, _periodDuration);
                  CycleDataStore.data.value = {
                    ...?CycleDataStore.data.value,
                    'cycleLength': _cycleLength,
                    'periodDuration': _periodDuration,
                    'durasi_haid': _periodDuration,
                  };
                  if (!context.mounted) return;
                  Navigator.pop(
                    context,
                    widget.profile.copyWith(
                      cycleLength: _cycleLength,
                      periodDuration: _periodDuration,
                    ),
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('$e')));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfilePalette.pinkAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                'Simpan',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CyclePickerCard extends StatelessWidget {
  final String question;
  final String label;
  final String valueText;
  final IconData icon;
  final VoidCallback onTap;

  const _CyclePickerCard({
    required this.question,
    required this.label,
    required this.valueText,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: ProfilePalette.navyCard.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xFFDCE7F7)),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ProfilePalette.pageBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: ProfilePalette.navyCard,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: ProfilePalette.navyCard,
                      ),
                    ),
                  ),
                  Text(
                    valueText,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: ProfilePalette.pinkAccent,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: ProfilePalette.navyCard.withValues(alpha: 0.55),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}