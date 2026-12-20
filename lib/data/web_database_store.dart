import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/anime.dart';
import '../models/user.dart';

/// Penyimpanan lokal berbasis SharedPreferences (localStorage) khusus untuk
/// platform Web sebagai pengganti SQLite (`sqflite`) yang tidak mendukung Web.
class WebDatabaseStore {
  static const _storageKey = 'aniverse_web_db_v2';

  bool _loaded = false;
  int _nextUserId = 1;
  int _nextAnimeId = 1;
  int _nextFavId = 1;

  final List<Map<String, dynamic>> _users = [];
  final List<Map<String, dynamic>> _animes = [];
  final List<Map<String, dynamic>> _favorites = [];

  Future<void> _ensureLoaded(
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        _nextUserId = data['nextUserId'] as int? ?? 1;
        _nextAnimeId = data['nextAnimeId'] as int? ?? 1;
        _nextFavId = data['nextFavId'] as int? ?? 1;
        _users
          ..clear()
          ..addAll(
            ((data['users'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map)),
          );
        _animes
          ..clear()
          ..addAll(
            ((data['animes'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map)),
          );
        _favorites
          ..clear()
          ..addAll(
            ((data['favorites'] as List?) ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map)),
          );
        _loaded = true;
        return;
      } catch (_) {
        // Jika data rusak, inisialisasi ulang dengan data bawaan.
      }
    }

    _users.clear();
    _animes.clear();
    _favorites.clear();
    _nextUserId = 1;
    _nextAnimeId = 1;
    _nextFavId = 1;

    for (final user in seedUsers()) {
      final map = user.toMap();
      map['id'] = _nextUserId++;
      _users.add(map);
    }
    for (final anime in seedAnimes()) {
      final map = anime.toMap();
      map['id'] = _nextAnimeId++;
      _animes.add(map);
    }
    _loaded = true;
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'nextUserId': _nextUserId,
        'nextAnimeId': _nextAnimeId,
        'nextFavId': _nextFavId,
        'users': _users,
        'animes': _animes,
        'favorites': _favorites,
      }),
    );
  }

  // ======================== USERS ========================

  Future<int> insertUser(
    User user,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final emailLower = user.email.toLowerCase();
    final exists = _users.any(
      (u) => (u['email'] as String).toLowerCase() == emailLower,
    );
    if (exists) {
      throw Exception('Email sudah terdaftar.');
    }
    final map = user.toMap();
    final id = _nextUserId++;
    map['id'] = id;
    _users.add(map);
    await _persist();
    return id;
  }

  Future<User?> getUserById(
    int id,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    for (final u in _users) {
      if (u['id'] == id) return User.fromMap(u);
    }
    return null;
  }

  Future<User?> getUserByEmail(
    String email,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final target = email.toLowerCase();
    for (final u in _users) {
      if ((u['email'] as String).toLowerCase() == target) {
        return User.fromMap(u);
      }
    }
    return null;
  }

  Future<User?> login(
    String emailOrName,
    String hashedPassword,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final target = emailOrName.toLowerCase();
    for (final u in _users) {
      final email = (u['email'] as String).toLowerCase();
      final name = (u['name'] as String).toLowerCase();
      if ((email == target || name == target) &&
          u['password'] == hashedPassword) {
        return User.fromMap(u);
      }
    }
    return null;
  }

  Future<List<User>> getUsers(
    String keyword,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final q = keyword.toLowerCase();
    final filtered = q.isEmpty
        ? List<Map<String, dynamic>>.from(_users)
        : _users.where((u) {
            final name = (u['name'] as String? ?? '').toLowerCase();
            final email = (u['email'] as String? ?? '').toLowerCase();
            return name.contains(q) || email.contains(q);
          }).toList();
    filtered.sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));
    return filtered.map(User.fromMap).toList();
  }

  Future<int> updateUser(
    User user,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final idx = _users.indexWhere((u) => u['id'] == user.id);
    if (idx == -1) return 0;
    _users[idx] = user.toMap();
    await _persist();
    return 1;
  }

  // ======================== ANIMES ========================

  Future<int> insertAnime(
    Anime anime,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final map = anime.toMap();
    final id = _nextAnimeId++;
    map['id'] = id;
    _animes.add(map);
    await _persist();
    return id;
  }

  Future<int> updateAnime(
    Anime anime,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final idx = _animes.indexWhere((a) => a['id'] == anime.id);
    if (idx == -1) return 0;
    _animes[idx] = anime.toMap();
    await _persist();
    return 1;
  }

  Future<void> syncBundledMedia(
    Map<String, List<String>> bundledMedia,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    var changed = false;
    for (final a in _animes) {
      final media = bundledMedia[a['judul_anime']];
      if (media == null) continue;
      final gambar = a['gambar'] as String? ?? '';
      if (gambar.isEmpty || gambar.startsWith('http')) {
        a['gambar'] = media[0];
        changed = true;
      }
      final trailer = a['trailer'] as String? ?? '';
      if (trailer.isEmpty || trailer == '-') {
        a['trailer'] = media[1];
        changed = true;
      }
    }
    if (changed) await _persist();
  }

  Future<List<Anime>> getAnimesMissingMedia(
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    return _animes
        .where((a) {
          final gambar = a['gambar'] as String? ?? '';
          final trailer = a['trailer'] as String? ?? '';
          return gambar.isEmpty || trailer.isEmpty;
        })
        .map(Anime.fromMap)
        .toList();
  }

  Future<void> updateAnimeMedia(
    int id,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes, {
    String? gambar,
    String? trailer,
  }) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final idx = _animes.indexWhere((a) => a['id'] == id);
    if (idx == -1) return;
    if (gambar != null) _animes[idx]['gambar'] = gambar;
    if (trailer != null) _animes[idx]['trailer'] = trailer;
    await _persist();
  }

  Future<int> deleteAnime(
    int id,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final before = _animes.length;
    _animes.removeWhere((a) => a['id'] == id);
    _favorites.removeWhere((f) => f['anime_id'] == id);
    if (_animes.length != before) {
      await _persist();
      return 1;
    }
    return 0;
  }

  Future<Anime?> getAnimeById(
    int id,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    for (final a in _animes) {
      if (a['id'] == id) return Anime.fromMap(a);
    }
    return null;
  }

  Future<List<Anime>> getLatestAnimes(
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes, {
    int? limit,
  }) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final list = List<Map<String, dynamic>>.from(_animes)
      ..sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));
    final sliced = limit != null ? list.take(limit) : list;
    return sliced.map(Anime.fromMap).toList();
  }

  Future<List<Anime>> getTopRatedAnimes(
    String keyword,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final q = keyword.toLowerCase();
    final filtered = q.isEmpty
        ? List<Map<String, dynamic>>.from(_animes)
        : _animes.where((a) {
            final title = (a['judul_anime'] as String? ?? '').toLowerCase();
            final studio = (a['studio'] as String? ?? '').toLowerCase();
            final genre = (a['genre'] as String? ?? '').toLowerCase();
            return title.contains(q) || studio.contains(q) || genre.contains(q);
          }).toList();
    filtered.sort((a, b) {
      final ratingCmp = ((b['rating'] as num?)?.toDouble() ?? 0)
          .compareTo((a['rating'] as num?)?.toDouble() ?? 0);
      if (ratingCmp != 0) return ratingCmp;
      return (a['judul_anime'] as String? ?? '')
          .compareTo(b['judul_anime'] as String? ?? '');
    });
    return filtered.map(Anime.fromMap).toList();
  }

  Future<List<Anime>> getMostFavoritedAnimes(
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final counts = <int, int>{};
    for (final f in _favorites) {
      final animeId = f['anime_id'] as int;
      counts[animeId] = (counts[animeId] ?? 0) + 1;
    }
    final list = List<Map<String, dynamic>>.from(_animes)
      ..sort((a, b) {
        final favCmp = (counts[b['id'] as int] ?? 0)
            .compareTo(counts[a['id'] as int] ?? 0);
        if (favCmp != 0) return favCmp;
        return ((b['rating'] as num?)?.toDouble() ?? 0)
            .compareTo((a['rating'] as num?)?.toDouble() ?? 0);
      });
    return list.map(Anime.fromMap).toList();
  }

  // ======================== FAVORITES ========================

  Future<bool> isFavorite(
    int userId,
    int animeId,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    return _favorites.any(
      (f) => f['user_id'] == userId && f['anime_id'] == animeId,
    );
  }

  Future<void> addFavorite(
    int userId,
    int animeId,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final exists = _favorites.any(
      (f) => f['user_id'] == userId && f['anime_id'] == animeId,
    );
    if (exists) return;
    _favorites.add({
      'id': _nextFavId++,
      'user_id': userId,
      'anime_id': animeId,
    });
    await _persist();
  }

  Future<void> removeFavorite(
    int userId,
    int animeId,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final before = _favorites.length;
    _favorites.removeWhere(
      (f) => f['user_id'] == userId && f['anime_id'] == animeId,
    );
    if (_favorites.length != before) {
      await _persist();
    }
  }

  Future<List<Anime>> getFavorites(
    int userId,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    final userFavs = _favorites.where((f) => f['user_id'] == userId).toList()
      ..sort((a, b) => (b['id'] as int).compareTo(a['id'] as int));
    final byId = {for (final a in _animes) a['id'] as int: a};
    final result = <Anime>[];
    for (final f in userFavs) {
      final animeMap = byId[f['anime_id'] as int];
      if (animeMap != null) result.add(Anime.fromMap(animeMap));
    }
    return result;
  }

  Future<Set<int>> getFavoriteIds(
    int userId,
    List<User> Function() seedUsers,
    List<Anime> Function() seedAnimes,
  ) async {
    await _ensureLoaded(seedUsers, seedAnimes);
    return _favorites
        .where((f) => f['user_id'] == userId)
        .map((f) => f['anime_id'] as int)
        .toSet();
  }
}
