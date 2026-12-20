import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../utils/platform_file_stub.dart'
    if (dart.library.io) '../utils/platform_file_io.dart';

/// Hasil pencarian anime dari Jikan API (MyAnimeList).
class JikanAnime {
  final int malId;
  final String title;
  final String studio;
  final String genre;
  final int episode;
  final double rating;
  final String sinopsis;
  final String imageUrl;
  final String trailerUrl;
  final String type;
  final int? year;

  JikanAnime({
    required this.malId,
    required this.title,
    required this.studio,
    required this.genre,
    required this.episode,
    required this.rating,
    required this.sinopsis,
    required this.imageUrl,
    this.trailerUrl = '',
    required this.type,
    this.year,
  });

  factory JikanAnime.fromJson(Map<String, dynamic> json) {
    String names(String key) => ((json[key] as List?) ?? [])
        .map((e) => (e as Map)['name'] as String)
        .join(', ');

    final images = (json['images'] as Map?)?['jpg'] as Map?;
    final trailer = json['trailer'] as Map?;
    final youtubeId = trailer?['youtube_id'] as String?;
    final trailerUrl = (youtubeId != null && youtubeId.isNotEmpty)
        ? 'https://www.youtube.com/watch?v=$youtubeId'
        : ((trailer?['url'] as String?) ?? '');
    return JikanAnime(
      malId: json['mal_id'] as int,
      title: (json['title_english'] ?? json['title']) as String,
      studio: names('studios'),
      genre: names('genres'),
      episode: json['episodes'] as int? ?? 0,
      rating: (json['score'] as num?)?.toDouble() ?? 0,
      sinopsis: ((json['synopsis'] as String?) ?? '')
          .replaceAll('[Written by MAL Rewrite]', '')
          .trim(),
      imageUrl: (images?['large_image_url'] ?? images?['image_url'] ?? '')
          as String,
      trailerUrl: trailerUrl,
      type: json['type'] as String? ?? '-',
      year: json['year'] as int?,
    );
  }
}

/// Integrasi ke Jikan API untuk fitur auto-fill data anime.
class JikanService {
  static const _baseUrl = 'https://api.jikan.moe/v4';

  /// Mencari anime berdasarkan judul.
  static Future<List<JikanAnime>> searchAnime(String keyword) async {
    final uri = Uri.parse(
      '$_baseUrl/anime',
    ).replace(queryParameters: {'q': keyword, 'limit': '10', 'sfw': 'true'});

    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode == 429) {
      throw Exception('Terlalu banyak permintaan, coba lagi sebentar.');
    }
    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data (kode ${response.statusCode}).');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final data = (body['data'] as List?) ?? [];
    return data
        .map((e) => JikanAnime.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String _norm(String t) =>
      t.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  /// Mencari satu anime yang paling cocok dengan judul (untuk poster/trailer).
  static Future<JikanAnime?> findBestMatch(String title) async {
    final results = await searchAnime(title);
    if (results.isEmpty) return null;
    final key = _norm(title);
    for (final r in results) {
      if (_norm(r.title) == key) return r;
    }
    return results.first;
  }

  /// Mengunduh poster dari URL lalu menyimpannya ke penyimpanan aplikasi.
  /// Pada Web, mengembalikan URL asli secara langsung.
  /// Mengembalikan path file lokal, atau URL asli jika unduhan gagal.
  static Future<String> downloadPoster(String url) async {
    if (kIsWeb) return url;
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return url;
      final saved = await saveBytesToAppDir(
        response.bodyBytes,
        subFolder: 'aniverse_posters',
        prefix: 'poster',
        ext: p.extension(Uri.parse(url).path),
      );
      return saved ?? url;
    } catch (_) {
      return url;
    }
  }
}
