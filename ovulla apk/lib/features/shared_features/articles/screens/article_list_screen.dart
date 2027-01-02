import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/shared_features/articles/data/article_data.dart';
import 'package:ovulla/features/shared_features/articles/screens/article_detail_screen.dart';

/// Card yang dipasang di bagian paling bawah home_screen (3 mode).
/// Tampilan: judul "Wawasan untuk anda" + arrow kanan ke ArtikelPage,
/// serta daftar kartu horizontal yang membuka ArtikelDetailPage saat diklik.
class WawasanUntukAndaCard extends StatelessWidget {
  final AppMode mode;

  const WawasanUntukAndaCard({super.key, required this.mode});

  static const Color _cardWhite = Color(0xFFFFFFFF);
  static const Color _textBlack = Color(0xFF111111);
  static const Color _ultraSoftDivider = Color(0xFFF1F4F9);

  void _goToDetail(BuildContext context, ArticleItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ArtikelDetailPage(
          judul: item.title,
          isi: item.content,
          gambar: item.imageAsset,
        ),
      ),
    );
  }

  void _goToArticleList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ArtikelPage(mode: mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<ArticleItem> items = ArticleRepository.flatListForMode(mode);

    return GestureDetector(
      onTap: () => _goToArticleList(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: _cardWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _ultraSoftDivider, width: 1),
          boxShadow: [
            BoxShadow(
              color: _textBlack.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Wawasan untuk Anda',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Kartu artikel horizontal sesuai tampilan gambar
            SizedBox(
              height: 212,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final ArticleItem item = items[index];
                  final Color fallbackBg = index.isEven
                      ? const Color(0xFFDCEAFB)
                      : const Color(0xFFF3DEC0);

                  return GestureDetector(
                    onTap: () => _goToDetail(context, item),
                    child: Container(
                      width: 170,
                      decoration: BoxDecoration(
                        color: fallbackBg,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: _textBlack.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            item.imageAsset,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              color: fallbackBg,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.auto_stories_rounded,
                                size: 44,
                                color: _textBlack.withValues(alpha: 0.22),
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  stops: const [0.35, 1.0],
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.75),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 12,
                            right: 12,
                            bottom: 12,
                            child: Text(
                              item.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                height: 1.25,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman kumpulan artikel ketika card / arrow kanan "Wawasan untuk anda" ditekan.
class ArtikelPage extends StatefulWidget {
  final AppMode mode;

  const ArtikelPage({super.key, required this.mode});

  @override
  State<ArtikelPage> createState() => _ArtikelPageState();
}

class _ArtikelPageState extends State<ArtikelPage> {
  static const Color _navy = Color(0xFF011837);
  static const Color _bg = Color(0xFFF8FAFC);
  static const Color _searchFill = Color(0xFFECEFF5);

  final TextEditingController _searchController = TextEditingController();
  late String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, List<ArticleItem>> _filteredSections(
    Map<String, List<ArticleItem>> source,
  ) {
    final Object raw = _searchQuery;
    final String q = raw is String ? raw.trim().toLowerCase() : '';
    if (q.isEmpty) return source;

    final Map<String, List<ArticleItem>> result = {};
    for (final entry in source.entries) {
      final sectionMatches = entry.key.toLowerCase().contains(q);
      final filteredItems = entry.value.where((item) {
        return sectionMatches ||
            item.title.toLowerCase().contains(q) ||
            item.content.toLowerCase().contains(q);
      }).toList();
      if (filteredItems.isNotEmpty) {
        result[entry.key] = filteredItems;
      }
    }
    return result;
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<ArticleItem>> artikelMode =
        ArticleRepository.sectionsForMode(widget.mode);
    final Map<String, List<ArticleItem>> filtered = _filteredSections(
      artikelMode,
    );
    final bool hasQuery = _searchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER: tombol back navy + judul tengah (tanpa icon bulan)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
              child: SizedBox(
                height: 40,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: _navy,
                          size: 22,
                        ),
                      ),
                    ),
                    Text(
                      'Artikel',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // KOTAK SEARCH ROUNDED DI BAWAH APP BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: _searchFill,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: _navy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Cari artikel...',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: _navy.withValues(alpha: 0.45),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    suffixIcon: hasQuery
                        ? IconButton(
                            onPressed: _clearSearch,
                            icon: Icon(
                              Icons.close_rounded,
                              color: _navy.withValues(alpha: 0.55),
                            ),
                          )
                        : Icon(
                            Icons.search_rounded,
                            color: _navy.withValues(alpha: 0.45),
                          ),
                  ),
                ),
              ),
            ),

            // DAFTAR BAGIAN ARTIKEL
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Artikel tidak ditemukan.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _navy.withValues(alpha: 0.55),
                        ),
                      ),
                    )
                  : ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      children: [
                        for (final judulBagian in filtered.keys) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                            child: Text(
                              judulBagian,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: _navy,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 212,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: filtered[judulBagian]!.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final ArticleItem artikel =
                                    filtered[judulBagian]![index];
                                final Color fallbackBg = index.isEven
                                    ? const Color(0xFFDCEAFB)
                                    : const Color(0xFFF3DEC0);

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ArtikelDetailPage(
                                          judul: artikel.title,
                                          isi: artikel.content,
                                          gambar: artikel.imageAsset,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    width: 170,
                                    decoration: BoxDecoration(
                                      color: fallbackBg,
                                      borderRadius: BorderRadius.circular(18),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.08,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.asset(
                                          artikel.imageAsset,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) =>
                                              Container(
                                                color: fallbackBg,
                                                alignment: Alignment.center,
                                                child: Icon(
                                                  Icons.auto_stories_rounded,
                                                  size: 44,
                                                  color: const Color(0xFF111111)
                                                      .withValues(alpha: 0.22),
                                                ),
                                              ),
                                        ),
                                        Positioned.fill(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                stops: const [0.35, 1.0],
                                                colors: [
                                                  Colors.transparent,
                                                  Colors.black.withValues(
                                                    alpha: 0.75,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 12,
                                          right: 12,
                                          bottom: 12,
                                          child: Text(
                                            artikel.title,
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              height: 1.25,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
