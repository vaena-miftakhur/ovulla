import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/models/cerita_models.dart';

class DetailCeritaScreen extends StatefulWidget {
  final CeritaPost initialPost;

  const DetailCeritaScreen({super.key, required this.initialPost});

  @override
  State<DetailCeritaScreen> createState() => _DetailCeritaScreenState();
}

class _DetailCeritaScreenState extends State<DetailCeritaScreen> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _bg = Color(0xFFF8FAFC);

  late CeritaPost _post;

  @override
  void initState() {
    super.initState();
    _post = widget.initialPost;
  }

  void _toggleLike() {
    setState(() {
      final nextLiked = !_post.isLiked;
      _post = _post.copyWith(
        isLiked: nextLiked,
        likes: nextLiked ? _post.likes + 1 : (_post.likes - 1).clamp(0, 999999),
      );
    });
  }

  void _toggleSave() {
    setState(() {
      final nextSaved = !_post.isSaved;
      _post = _post.copyWith(
        isSaved: nextSaved,
        saves: nextSaved ? _post.saves + 1 : (_post.saves - 1).clamp(0, 999999),
      );
    });
  }

  void _sharePost() {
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

  Future<void> _openCommentComposer() async {
    final controller = TextEditingController();
    bool anon = true;

    final submitted = await showModalBottomSheet<CeritaComment>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: _navy.withValues(alpha: 0.45),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final canSend = controller.text.trim().isNotEmpty;

            return Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, bottomInset + 12),
              child: Material(
                color: Colors.white,
                elevation: 12,
                borderRadius: BorderRadius.circular(26),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: _navy,
                            child: Text(
                              anon ? 'A' : 'K',
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => setModalState(() => anon = !anon),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _pink.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                anon
                                    ? 'Balas sebagai Anonim'
                                    : 'Balas sebagai Kamu',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _navy,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close_rounded, size: 20),
                            color: _navy.withValues(alpha: 0.6),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: controller,
                        autofocus: true,
                        minLines: 2,
                        maxLines: 5,
                        onChanged: (_) => setModalState(() {}),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14.5,
                          color: _navy,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Ketik balasanmu di sini...',
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: _navy.withValues(alpha: 0.45),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          FilledButton(
                            onPressed: canSend
                                ? () {
                                    Navigator.pop(
                                      sheetContext,
                                      CeritaComment(
                                        id: DateTime.now()
                                            .microsecondsSinceEpoch
                                            .toString(),
                                        author: anon ? 'Anonim' : 'Kamu',
                                        timeAgo: 'Baru saja',
                                        text: controller.text.trim(),
                                        isAnonymous: anon,
                                      ),
                                    );
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _pink,
                              disabledBackgroundColor: _navy.withValues(
                                alpha: 0.14,
                              ),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                            ),
                            child: Text(
                              'Kirim',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    controller.dispose();

    if (submitted == null || !mounted) return;
    setState(() {
      _post = _post.copyWith(comments: [..._post.comments, submitted]);
    });
  }

  Widget _fullDivider() =>
      Divider(height: 1, thickness: 1, color: _navy.withValues(alpha: 0.09));

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _post);
      },
      child: Scaffold(
        backgroundColor: _bg,
        appBar: AppBar(
          backgroundColor: _bg,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context, _post),
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _navy),
          ),
          title: Text(
            'Postingan',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _navy,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 108),
          children: [
            // Postingan utama tanpa card: teks & aksi sejajar nama user
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: _navy,
                    child: Text(
                      _post.author.characters.first.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _post.author,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: _navy,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '· ${_post.timeAgo}',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: _navy.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _post.content,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.5,
                            height: 1.55,
                            color: _navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                _DetailActionItem(
                                  icon: _post.isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  label: '${_post.likes}',
                                  active: _post.isLiked,
                                  activeColor: _pink,
                                  navy: _navy,
                                  onTap: _toggleLike,
                                ),
                                const SizedBox(width: 20),
                                _DetailActionItem(
                                  icon: Icons.chat_bubble_outline_rounded,
                                  label: '${_post.comments.length}',
                                  active: false,
                                  activeColor: _pink,
                                  navy: _navy,
                                  onTap: _openCommentComposer,
                                ),
                                const SizedBox(width: 20),
                                _DetailActionItem(
                                  icon: _post.isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  label: '${_post.saves}',
                                  active: _post.isSaved,
                                  activeColor: _pink,
                                  navy: _navy,
                                  onTap: _toggleSave,
                                ),
                              ],
                            ),
                            InkWell(
                              onTap: _sharePost,
                              borderRadius: BorderRadius.circular(999),
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(
                                  Icons.ios_share_rounded,
                                  size: 18,
                                  color: _navy.withValues(alpha: 0.72),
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
            _fullDivider(),

            // Header komentar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Text(
                'Komentar (${_post.comments.length})',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: _navy,
                ),
              ),
            ),

            if (_post.comments.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
                child: Text(
                  'Belum ada komentar. Jadilah yang pertama memberi dukungan.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: _navy.withValues(alpha: 0.55),
                  ),
                ),
              )
            else
              for (var i = 0; i < _post.comments.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Samakan lebar slot dengan avatar postingan agar sejajar presisi
                      SizedBox(
                        width: 40,
                        child: Center(
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: _navy.withValues(alpha: 0.88),
                            child: Text(
                              _post.comments[i].author.characters.first
                                  .toUpperCase(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _post.comments[i].author,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: _navy,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '· ${_post.comments[i].timeAgo}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.8,
                                    color: _navy.withValues(alpha: 0.52),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _post.comments[i].text,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                height: 1.5,
                                color: _navy.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (i != _post.comments.length - 1) _fullDivider(),
              ],
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: _bg,
              border: Border(
                top: BorderSide(color: _navy.withValues(alpha: 0.09)),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: InkWell(
              onTap: _openCommentComposer,
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: _navy.withValues(alpha: 0.16)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tulis komentar...',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: _navy.withValues(alpha: 0.52),
                        ),
                      ),
                    ),
                    const Icon(Icons.edit_rounded, size: 18, color: _pink),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color activeColor;
  final Color navy;
  final VoidCallback onTap;

  const _DetailActionItem({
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
