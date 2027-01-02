import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/data/ovulla_mock_data.dart';
import 'package:ovulla/core/data/ovulla_schema.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

/// Menampilkan catatan, arahan, & tindak lanjut dari Bidan Mitra
/// berdasarkan data siklus, jadwal KB, dan hasil screening pasien.
class CatatanBidanScreen extends StatelessWidget {
  const CatatanBidanScreen({super.key});

  Color _statusBg(String status) {
    switch (status) {
      case 'Perlu Follow-up':
        return const Color(0xFFFEF3C7);
      case 'Selesai':
        return const Color(0xFFDCFCE7);
      default:
        return const Color(0xFFE0F2FE);
    }
  }

  Color _statusFg(String status) {
    switch (status) {
      case 'Perlu Follow-up':
        return const Color(0xFFB45309);
      case 'Selesai':
        return const Color(0xFF15803D);
      default:
        return const Color(0xFF0369A1);
    }
  }

  void _showDetail(BuildContext context, EdukasiBidanRecord item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: ProfilePalette.pinkAccent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.kategori,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: ProfilePalette.pinkAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBg(item.status),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.status,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: _statusFg(item.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.judul,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: ProfilePalette.navyCard,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${item.namaBidan} · ${item.tanggalLabel}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: ProfilePalette.navyCard.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ProfilePalette.pageBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                item.isi,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  height: 1.55,
                  color: ProfilePalette.navyCard.withValues(alpha: 0.88),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 18,
                  color: ProfilePalette.pinkAccent,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tindak lanjut: ${item.tindakLanjut}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ProfilePalette.navyCard,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notes = <EdukasiBidanRecord>[]; // menunggu data dari backend

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Catatan Bidan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: notes.isEmpty
          ? const Center(child: Text('Belum ada catatan dari bidan.'))
          : ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        itemCount: notes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = notes[index];
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              onTap: () => _showDetail(context, item),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFDCE7F7)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            item.tindakLanjut,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: ProfilePalette.pinkAccent,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusBg(item.status),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            item.status,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: _statusFg(item.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.judul,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: ProfilePalette.navyCard,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.isi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        height: 1.45,
                        color: ProfilePalette.navyCard.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${item.namaBidan} · ${item.tanggalLabel}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: ProfilePalette.navyCard.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
