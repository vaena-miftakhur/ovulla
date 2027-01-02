import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ArtikelDetailPage extends StatefulWidget {
  final String judul;
  final String isi;
  final String gambar;
  final String author;
  final String publishedAt;
  final bool initialSaved;

  const ArtikelDetailPage({
    super.key,
    required this.judul,
    required this.isi,
    required this.gambar,
    this.author = 'Tim Medis Ovulla',
    this.publishedAt = '20 Des 2026',
    this.initialSaved = false,
  });

  @override
  State<ArtikelDetailPage> createState() => _ArtikelDetailPageState();
}

class _ArtikelDetailPageState extends State<ArtikelDetailPage> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _bg = Color(0xFFF8FAFC);

  late bool _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = widget.initialSaved;
  }

  void _toggleSave() {
    setState(() => _isSaved = !_isSaved);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _navy,
        content: Text(
          _isSaved ? 'Artikel disimpan.' : 'Artikel dihapus dari simpanan.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _shareArticle() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _navy,
        content: Text(
          'Tautan artikel disalin.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(top: 22, bottom: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tombol kembali icon-only warna navy (tidak terlalu ke atas)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IconButton(
                  onPressed: () => Navigator.pop(context, _isSaved),
                  tooltip: 'Kembali',
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 21,
                    color: _navy,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 1. Judul besar & bold di paling atas
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  widget.judul,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 25,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: _navy,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 2. Keterangan penulis & waktu terbit
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Text(
                      widget.author,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _navy.withValues(alpha: 0.85),
                      ),
                    ),
                    Text(
                      ' · ${widget.publishedAt}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: _navy.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 3. Tombol Save & Share (icon saja)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _ArticleIconButton(
                      icon: _isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      tooltip: _isSaved ? 'Tersimpan' : 'Simpan',
                      active: _isSaved,
                      activeColor: _pink,
                      navy: _navy,
                      onTap: _toggleSave,
                    ),
                    const SizedBox(width: 10),
                    _ArticleIconButton(
                      icon: Icons.ios_share_rounded,
                      tooltip: 'Bagikan',
                      active: false,
                      activeColor: _pink,
                      navy: _navy,
                      onTap: _shareArticle,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Garis samar full-bleed dari ujung ke ujung
              Divider(
                height: 1,
                thickness: 1,
                color: _navy.withValues(alpha: 0.09),
              ),
              const SizedBox(height: 18),

              // 4. Foto artikel
              Container(
                width: double.infinity,
                height: 215,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E4F8),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _navy.withValues(alpha: 0.08)),
                ),
                child: Image.asset(
                  widget.gambar,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 48,
                      color: _pink,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 5. Isi artikel di bawah foto
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  widget.isi,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    height: 1.7,
                    color: _navy.withValues(alpha: 0.92),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool active;
  final Color activeColor;
  final Color navy;
  final VoidCallback onTap;

  const _ArticleIconButton({
    required this.icon,
    required this.tooltip,
    required this.active,
    required this.activeColor,
    required this.navy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = active
        ? activeColor.withValues(alpha: 0.45)
        : navy.withValues(alpha: 0.16);
    final fgColor = active ? activeColor : navy;

    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: active ? activeColor.withValues(alpha: 0.1) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor),
          ),
          child: Icon(icon, size: 19, color: fgColor),
        ),
      ),
    );
  }
}
