class CeritaComment {
  final String id;
  final String userId;
  final String author;
  final String timeAgo;
  final String text;
  final bool isAnonymous;

  const CeritaComment({
    required this.id,
    this.userId = '',
    required this.author,
    required this.timeAgo,
    required this.text,
    this.isAnonymous = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'penulis': author,
    'is_anonim': isAnonymous,
    'waktu_label': timeAgo,
    'isi': text,
  };
}

class CeritaPost {
  final String id;
  final String userId;
  final String author;
  final String? penulisAsli;
  final String judul;
  final String kategori;
  final String tanggal;
  final String timeAgo;
  final String content;
  final bool isAnonymous;
  final int likes;
  final bool isLiked;
  final int saves;
  final bool isSaved;
  final List<CeritaComment> comments;

  const CeritaPost({
    required this.id,
    this.userId = '',
    required this.author,
    this.penulisAsli,
    this.judul = '',
    this.kategori = 'Umum',
    this.tanggal = '',
    required this.timeAgo,
    required this.content,
    this.isAnonymous = true,
    this.likes = 0,
    this.isLiked = false,
    this.saves = 0,
    this.isSaved = false,
    this.comments = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'penulis': penulisAsli ?? author,
    'is_anonim': isAnonymous,
    'judul': judul,
    'konten': content,
    'kategori': kategori,
    'waktu_label': timeAgo,
    'tanggal_iso': tanggal,
    'jumlah_suka': likes,
    'jumlah_simpan': saves,
    'comments': comments.map((c) => c.toJson()).toList(),
  };

  CeritaPost copyWith({
    String? userId,
    String? author,
    String? penulisAsli,
    String? judul,
    String? kategori,
    String? tanggal,
    String? content,
    bool? isAnonymous,
    int? likes,
    bool? isLiked,
    int? saves,
    bool? isSaved,
    List<CeritaComment>? comments,
  }) {
    return CeritaPost(
      id: id,
      userId: userId ?? this.userId,
      author: author ?? this.author,
      penulisAsli: penulisAsli ?? this.penulisAsli,
      judul: judul ?? this.judul,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
      timeAgo: timeAgo,
      content: content ?? this.content,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      saves: saves ?? this.saves,
      isSaved: isSaved ?? this.isSaved,
      comments: comments ?? this.comments,
    );
  }
}