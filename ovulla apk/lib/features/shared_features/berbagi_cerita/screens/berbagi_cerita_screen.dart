import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/core/data/ovulla_mock_data.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/models/cerita_models.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/screens/buat_cerita_screen.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/screens/detail_cerita_screen.dart';

class BerbagiCeritaScreen extends StatefulWidget {
  const BerbagiCeritaScreen({super.key});

  @override
  State<BerbagiCeritaScreen> createState() => _BerbagiCeritaScreenState();
}

class _BerbagiCeritaScreenState extends State<BerbagiCeritaScreen> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _bg = Color(0xFFF8FAFC);
  static const Color _searchFill = Color(0xFFECEFF5);

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<CeritaPost> _posts = OvullaMockData.createCeritaPosts();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CeritaPost> get _filteredPosts {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _posts;
    return _posts
        .where(
          (p) =>
              p.content.toLowerCase().contains(q) ||
              p.author.toLowerCase().contains(q),
        )
        .toList();
  }

  Future<void> _openCreatePost() async {
    final created = await Navigator.push<CeritaPost>(
      context,
      MaterialPageRoute(builder: (_) => const BuatCeritaScreen()),
    );
    if (created == null || !mounted) return;
    setState(() => _posts.insert(0, created));
  }

  Future<void> _openDetail(CeritaPost post) async {
    final idx = _posts.indexWhere((p) => p.id == post.id);
    if (idx < 0) return;

    final updated = await Navigator.push<CeritaPost>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailCeritaScreen(initialPost: _posts[idx]),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() => _posts[idx] = updated);
  }

  void _toggleLike(String id) {
    final idx = _posts.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    final current = _posts[idx];
    final nextLiked = !current.isLiked;
    setState(() {
      _posts[idx] = current.copyWith(
        isLiked: nextLiked,
        likes: nextLiked
            ? current.likes + 1
            : (current.likes - 1).clamp(0, 999999),
      );
    });
  }

  void _toggleSave(String id) {
    final idx = _posts.indexWhere((p) => p.id == id);
    if (idx < 0) return;
    final current = _posts[idx];
    final nextSaved = !current.isSaved;
    setState(() {
      _posts[idx] = current.copyWith(
        isSaved: nextSaved,
        saves: nextSaved
            ? current.saves + 1
            : (current.saves - 1).clamp(0, 999999),
      );
    });
  }

  void _sharePost(CeritaPost post) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _navy,
        content: Text(
          'Tautan cerita disalin.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredPosts;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              children: [
                // Header tengah dengan jarak turun yang nyaman (tanpa icon search)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 12),
                  child: Center(
                    child: Text(
                      'Berbagi Cerita',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: _navy,
                      ),
                    ),
                  ),
                ),

                // Kotak search rounded di bawah judul sebelum postingan
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _searchFill,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: _navy,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cari cerita atau penulis...',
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
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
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

                // Daftar postingan
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Text(
                            'Cerita tidak ditemukan.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _navy.withValues(alpha: 0.55),
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 4, 18, 120),
                          itemCount: items.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            thickness: 1,
                            color: _navy.withValues(alpha: 0.09),
                          ),
                          itemBuilder: (context, index) {
                            final post = items[index];
                            return InkWell(
                              onTap: () => _openDetail(post),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 19,
                                      backgroundColor: index.isEven
                                          ? _navy
                                          : _pink,
                                      child: Text(
                                        post.author.characters.first
                                            .toUpperCase(),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                post.author,
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: _navy,
                                                    ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '· ${post.timeAgo}',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      color: _navy.withValues(
                                                        alpha: 0.55,
                                                      ),
                                                    ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            post.content,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14.5,
                                              height: 1.5,
                                              color: _navy,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  _ActionItem(
                                                    icon: post.isLiked
                                                        ? Icons.favorite_rounded
                                                        : Icons
                                                              .favorite_border_rounded,
                                                    label: '${post.likes}',
                                                    active: post.isLiked,
                                                    activeColor: _pink,
                                                    navy: _navy,
                                                    onTap: () =>
                                                        _toggleLike(post.id),
                                                  ),
                                                  const SizedBox(width: 20),
                                                  _ActionItem(
                                                    icon: Icons
                                                        .chat_bubble_outline_rounded,
                                                    label:
                                                        '${post.comments.length}',
                                                    active: false,
                                                    activeColor: _pink,
                                                    navy: _navy,
                                                    onTap: () =>
                                                        _openDetail(post),
                                                  ),
                                                  const SizedBox(width: 20),
                                                  _ActionItem(
                                                    icon: post.isSaved
                                                        ? Icons.bookmark_rounded
                                                        : Icons
                                                              .bookmark_border_rounded,
                                                    label: '${post.saves}',
                                                    active: post.isSaved,
                                                    activeColor: _pink,
                                                    navy: _navy,
                                                    onTap: () =>
                                                        _toggleSave(post.id),
                                                  ),
                                                ],
                                              ),
                                              InkWell(
                                                onTap: () => _sharePost(post),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                child: Padding(
                                                  padding: const EdgeInsets.all(
                                                    4,
                                                  ),
                                                  child: Icon(
                                                    Icons.ios_share_rounded,
                                                    size: 18,
                                                    color: _navy.withValues(
                                                      alpha: 0.72,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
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

            // Tombol '+' navy mengambang di posisi bawah (tidak mepet ke tepi)
            Positioned(
              right: 20,
              bottom: 92,
              child: Material(
                color: _navy,
                elevation: 6,
                shadowColor: _navy.withValues(alpha: 0.35),
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _openCreatePost,
                  customBorder: const CircleBorder(),
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final Color navy;
  final VoidCallback onTap;

  const _ActionItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.activeColor,
    required this.navy,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? activeColor : navy.withValues(alpha: 0.72);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
