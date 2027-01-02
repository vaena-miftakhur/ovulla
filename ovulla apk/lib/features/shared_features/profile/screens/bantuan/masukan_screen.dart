import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/profile/theme/profile_palette.dart';

class MasukanScreen extends StatefulWidget {
  /// Opsional: sambungkan dengan ImagePicker().pickImage(source: ImageSource.gallery)
  /// Jika null, akan memakai simulasi lampiran demo agar UI tetap bisa diuji langsung.
  final Future<String?> Function()? onPickImagePath;

  const MasukanScreen({super.key, this.onPickImagePath});

  @override
  State<MasukanScreen> createState() => _MasukanScreenState();
}

class _MasukanScreenState extends State<MasukanScreen> {
  final TextEditingController _feedbackCtrl = TextEditingController();
  String? _attachedImagePath;
  bool _hasSimulatedAttachment = false;

  bool get _canSubmit => _feedbackCtrl.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _feedbackCtrl.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _feedbackCtrl.removeListener(_onTextChanged);
    _feedbackCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleAttachPhoto() async {
    if (widget.onPickImagePath != null) {
      final path = await widget.onPickImagePath!.call();
      if (path != null && path.isNotEmpty && mounted) {
        setState(() {
          _attachedImagePath = path;
          _hasSimulatedAttachment = false;
        });
      }
      return;
    }

    // Fallback kalau belum dihubungkan ke package image_picker
    setState(() {
      _hasSimulatedAttachment = true;
      _attachedImagePath = null;
    });
  }

  void _removeAttachment() {
    setState(() {
      _attachedImagePath = null;
      _hasSimulatedAttachment = false;
    });
  }

  void _submitFeedback() {
    if (!_canSubmit) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Terima kasih! Masukan kamu untuk Ovulla sudah terkirim.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: ProfilePalette.navyCard,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final hasAttachment =
        _attachedImagePath != null || _hasSimulatedAttachment;

    return Scaffold(
      backgroundColor: ProfilePalette.pageBg,
      appBar: AppBar(
        backgroundColor: ProfilePalette.pageBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Masukan',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: ProfilePalette.navyCard,
          ),
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Text(
            'Ceritakan masukan atau saranmu',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ProfilePalette.navyCard.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 8),

          // Kotak input masukan (card putih)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFDCE7F7)),
            ),
            child: TextField(
              controller: _feedbackCtrl,
              maxLines: 6,
              minLines: 5,
              textInputAction: TextInputAction.newline,
              style: GoogleFonts.plusJakartaSans(
                color: ProfilePalette.navyCard,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
              decoration: InputDecoration(
                hintText:
                    'Tulis ide fitur, kendala yang kamu alami, atau hal yang bisa membuat Ovulla lebih baik...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  color: ProfilePalette.navyCard.withValues(alpha: 0.42),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Lampiran foto (opsional)',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ProfilePalette.navyCard.withValues(alpha: 0.75),
            ),
          ),
          const SizedBox(height: 8),

          // Card putih untuk lampiran foto
          if (!hasAttachment)
            Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: Color(0xFFDCE7F7)),
              ),
              child: InkWell(
                onTap: _handleAttachPhoto,
                borderRadius: BorderRadius.circular(22),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 22,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: ProfilePalette.pageBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 24,
                          color: ProfilePalette.navyCard,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tambahkan foto pendukung',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ProfilePalette.navyCard,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Unggah tangkapan layar atau foto (JPG, PNG)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: ProfilePalette.navyCard.withValues(alpha: 0.58),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFDCE7F7)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: _attachedImagePath != null
                        ? Image.file(
                            File(_attachedImagePath!),
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 64,
                            height: 64,
                            color: ProfilePalette.pageBg,
                            child: const Icon(
                              Icons.image_outlined,
                              size: 28,
                              color: ProfilePalette.navyCard,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _attachedImagePath != null
                              ? _attachedImagePath!.split('/').last
                              : 'lampiran_pendukung.png',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: ProfilePalette.navyCard,
                          ),
                        ),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: _handleAttachPhoto,
                          child: Text(
                            'Ganti foto',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: ProfilePalette.pinkAccent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _removeAttachment,
                    tooltip: 'Hapus lampiran',
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: ProfilePalette.navyCard.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 28),

          // Button Kirim Masukan (abu saat kosong, pink saat sudah ketik)
          SizedBox(
            height: 54,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                color: _canSubmit
                    ? ProfilePalette.pinkAccent
                    : const Color(0xFFE2E6EE),
                borderRadius: BorderRadius.circular(999),
              ),
              child: ElevatedButton(
                onPressed: _canSubmit ? _submitFeedback : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9AA3B2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                child: Text(
                  'Kirim Masukan',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}