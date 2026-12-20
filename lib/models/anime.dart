/// Model data Anime (setara dengan tabel `animes` pada proposal).
class Anime {
  final int? id;
  final String judulAnime;
  final String studio;
  final String genre;
  final int episode;
  final String sinopsis;
  final double rating;

  /// Path file poster di perangkat, atau URL gambar (dari Jikan API).
  final String gambar;

  /// URL trailer (YouTube). Kosong = belum dicari, '-' = tidak ditemukan.
  final String trailer;
  final String createdAt;

  Anime({
    this.id,
    required this.judulAnime,
    required this.studio,
    required this.genre,
    required this.episode,
    required this.sinopsis,
    required this.rating,
    this.gambar = '',
    this.trailer = '',
    String? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().toIso8601String();

  factory Anime.fromMap(Map<String, dynamic> map) {
    return Anime(
      id: map['id'] as int?,
      judulAnime: map['judul_anime'] as String,
      studio: map['studio'] as String? ?? '-',
      genre: map['genre'] as String? ?? '-',
      episode: map['episode'] as int? ?? 0,
      sinopsis: map['sinopsis'] as String? ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      gambar: map['gambar'] as String? ?? '',
      trailer: map['trailer'] as String? ?? '',
      createdAt: map['created_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'judul_anime': judulAnime,
      'studio': studio,
      'genre': genre,
      'episode': episode,
      'sinopsis': sinopsis,
      'rating': rating,
      'gambar': gambar,
      'trailer': trailer,
      'created_at': createdAt,
    };
  }

  /// True jika anime punya trailer yang bisa diputar.
  bool get hasTrailer => trailer.startsWith('http');

  /// Daftar genre dalam bentuk list (genre disimpan dipisah koma).
  List<String> get genreList => genre
      .split(',')
      .map((g) => g.trim())
      .where((g) => g.isNotEmpty)
      .toList();
}
