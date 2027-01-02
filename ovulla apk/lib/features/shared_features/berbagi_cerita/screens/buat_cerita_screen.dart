import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ovulla/features/shared_features/berbagi_cerita/models/cerita_models.dart';

class BuatCeritaScreen extends StatefulWidget {
  const BuatCeritaScreen({super.key});

  @override
  State<BuatCeritaScreen> createState() => _BuatCeritaScreenState();
}

class _BuatCeritaScreenState extends State<BuatCeritaScreen> {
  static const Color _navy = Color(0xFF011837);
  static const Color _pink = Color(0xFFFD36AB);
  static const Color _bg = Color(0xFFF8FAFC);

  final TextEditingController _controller = TextEditingController();
  bool _isAnonymous = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submitPost() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final newPost = CeritaPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      author: _isAnonymous ? 'Anonim' : 'Kamu',
      timeAgo: 'Baru saja',
      content: text,
      isAnonymous: _isAnonymous,
      likes: 0,
      isLiked: false,
      comments: const [],
    );

    Navigator.pop(context, newPost);
  }

  @override
  Widget build(BuildContext context) {
    final canPost = _controller.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded, color: _navy),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton(
              onPressed: canPost ? _submitPost : null,
              style: FilledButton.styleFrom(
                backgroundColor: _pink,
                disabledBackgroundColor: _navy.withValues(alpha: 0.14),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: Text(
                'Posting',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: _navy,
                    child: Text(
                      _isAnonymous ? 'A' : 'K',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () => setState(() => _isAnonymous = !_isAnonymous),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _navy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: _navy.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isAnonymous ? 'Anonim' : 'Tampilkan nama',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: _navy,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 18,
                            color: _navy,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  maxLines: null,
                  expands: true,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    height: 1.5,
                    color: _navy,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Ceritakan pengalaman atau unek-unekmu...',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      fontSize: 15.5,
                      color: _navy.withValues(alpha: 0.42),
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.public_rounded, size: 17, color: _pink),
                  const SizedBox(width: 6),
                  Text(
                    'Semua anggota bisa membaca & membalas',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _navy.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}