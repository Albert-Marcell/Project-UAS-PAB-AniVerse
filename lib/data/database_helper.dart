import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/anime.dart';
import '../models/user.dart';
import 'session.dart';
import 'web_database_store.dart';

/// Penyimpanan data lokal menggunakan SQLite (Android/iOS/Windows/Linux/macOS)
/// dan SharedPreferences JSON store saat dijalankan di Web.
///
/// Tabel yang dibuat mengikuti rancangan basis data pada proposal:
/// `users`, `animes`, dan `favorites`.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;
  final WebDatabaseStore _webStore = WebDatabaseStore();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'aniverse.db'),
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// v2: kolom `trailer` pada tabel animes.
  /// v3: kolom `bio` pada tabel users (sesuai proposal 3.3.5).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE animes ADD COLUMN trailer TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN bio TEXT');
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        birthdate TEXT,
        is_admin INTEGER NOT NULL DEFAULT 0,
        avatar TEXT,
        bio TEXT,
        created_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE animes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul_anime TEXT NOT NULL,
        studio TEXT,
        genre TEXT,
        episode INTEGER,
        sinopsis TEXT,
        rating REAL,
        gambar TEXT,
        trailer TEXT,
        created_at TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        anime_id INTEGER NOT NULL,
        UNIQUE(user_id, anime_id),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (anime_id) REFERENCES animes(id) ON DELETE CASCADE
      )
    ''');
    await _seed(db);
  }

  static List<User> _seedUsers() => [
        User(
          name: 'Admin AniVerse',
          email: 'admin@aniverse.com',
          password: hashPassword('admin123'),
          birthdate: '2004-01-01',
          isAdmin: true,
          bio: 'Pengelola katalog anime dan kurator rekomendasi musiman.',
        ),
        User(
          name: 'Member',
          email: 'member@aniverse.com',
          password: hashPassword('member123'),
          birthdate: '2005-06-15',
          bio: 'Penggemar anime fantasy, action, dan slice of life.',
        ),
      ];

  static List<Anime> _seedAnimes() => [
        Anime(
          judulAnime: 'Frieren: Beyond Journey\'s End',
          studio: 'Madhouse',
          genre: 'Adventure, Drama, Fantasy',
          episode: 28,
          rating: 9.3,
          sinopsis:
              'Setelah kelompok pahlawan mengalahkan Raja Iblis, penyihir elf '
              'Frieren memulai perjalanan baru untuk memahami arti waktu dan '
              'hubungan dengan manusia di sekitarnya.',
        ),
        Anime(
          judulAnime: 'Jujutsu Kaisen',
          studio: 'MAPPA',
          genre: 'Action, Supernatural',
          episode: 24,
          rating: 8.6,
          sinopsis:
              'Yuji Itadori menelan jari terkutuk milik Ryomen Sukuna dan '
              'bergabung dengan sekolah penyihir jujutsu untuk melawan kutukan.',
        ),
        Anime(
          judulAnime: 'Spy x Family',
          studio: 'Wit Studio, CloverWorks',
          genre: 'Action, Comedy',
          episode: 25,
          rating: 8.5,
          sinopsis:
              'Seorang mata-mata harus membentuk keluarga palsu bersama seorang '
              'pembunuh bayaran dan anak yang bisa membaca pikiran.',
        ),
        Anime(
          judulAnime: 'Demon Slayer: Kimetsu no Yaiba',
          studio: 'ufotable',
          genre: 'Action, Fantasy',
          episode: 26,
          rating: 8.4,
          sinopsis:
              'Tanjiro Kamado menjadi pemburu iblis demi menyelamatkan adiknya, '
              'Nezuko, yang berubah menjadi iblis.',
        ),
        Anime(
          judulAnime: 'Attack on Titan',
          studio: 'Wit Studio',
          genre: 'Action, Drama, Suspense',
          episode: 25,
          rating: 8.5,
          sinopsis:
              'Umat manusia hidup di balik tembok raksasa untuk berlindung dari '
              'Titan pemakan manusia, hingga suatu hari tembok itu runtuh.',
        ),
        Anime(
          judulAnime: 'Oshi no Ko',
          studio: 'Doga Kobo',
          genre: 'Drama, Supernatural',
          episode: 11,
          rating: 8.6,
          sinopsis:
              'Kisah dunia hiburan Jepang dari sudut pandang anak-anak seorang '
              'idola terkenal, lengkap dengan sisi gelapnya.',
        ),
        Anime(
          judulAnime: 'Solo Leveling',
          studio: 'A-1 Pictures',
          genre: 'Action, Adventure, Fantasy',
          episode: 12,
          rating: 8.3,
          sinopsis:
              'Sung Jinwoo, hunter terlemah, mendapatkan kemampuan misterius '
              'untuk naik level tanpa batas.',
        ),
        Anime(
          judulAnime: 'Your Name',
          studio: 'CoMix Wave Films',
          genre: 'Drama, Romance, Supernatural',
          episode: 1,
          rating: 8.8,
          sinopsis:
              'Dua remaja yang tidak saling kenal tiba-tiba bertukar tubuh dan '
              'berusaha menemukan satu sama lain.',
        ),
      ];

  /// Data awal: satu akun admin, satu akun member, dan beberapa anime contoh.
  Future<void> _seed(Database db) async {
    for (final user in _seedUsers()) {
      await db.insert('users', user.toMap());
    }
    for (final anime in _seedAnimes()) {
      await db.insert('animes', anime.toMap());
    }
  }

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  // ======================== USERS ========================

  Future<int> insertUser(User user) async {
    if (kIsWeb) {
      return _webStore.insertUser(user, _seedUsers, _seedAnimes);
    }
    final db = await database;
    return db.insert('users', user.toMap());
  }

  Future<User?> getUserById(int id) async {
    if (kIsWeb) {
      return _webStore.getUserById(id, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<User?> getUserByEmail(String email) async {
    if (kIsWeb) {
      return _webStore.getUserByEmail(email, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase()],
    );
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  /// Login bisa menggunakan email atau username (nama).
  Future<User?> login(String emailOrName, String password) async {
    if (kIsWeb) {
      return _webStore.login(
        emailOrName,
        hashPassword(password),
        _seedUsers,
        _seedAnimes,
      );
    }
    final db = await database;
    final rows = await db.query(
      'users',
      where: '(LOWER(email) = ? OR LOWER(name) = ?) AND password = ?',
      whereArgs: [
        emailOrName.toLowerCase(),
        emailOrName.toLowerCase(),
        hashPassword(password),
      ],
    );
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<List<User>> getUsers({String keyword = ''}) async {
    if (kIsWeb) {
      return _webStore.getUsers(keyword, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'users',
      where: keyword.isEmpty ? null : 'name LIKE ? OR email LIKE ?',
      whereArgs: keyword.isEmpty ? null : ['%$keyword%', '%$keyword%'],
      orderBy: 'id ASC',
    );
    return rows.map(User.fromMap).toList();
  }

  Future<int> updateUser(User user) async {
    if (kIsWeb) {
      return _webStore.updateUser(user, _seedUsers, _seedAnimes);
    }
    final db = await database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ======================== ANIMES ========================

  Future<int> insertAnime(Anime anime) async {
    if (kIsWeb) {
      return _webStore.insertAnime(anime, _seedUsers, _seedAnimes);
    }
    final db = await database;
    return db.insert('animes', anime.toMap());
  }

  Future<int> updateAnime(Anime anime) async {
    if (kIsWeb) {
      return _webStore.updateAnime(anime, _seedUsers, _seedAnimes);
    }
    final db = await database;
    return db.update(
      'animes',
      anime.toMap(),
      where: 'id = ?',
      whereArgs: [anime.id],
    );
  }

  /// Poster (folder assets/) dan tautan trailer untuk anime bawaan.
  /// Semua disimpan lokal di aplikasi, tanpa mengakses internet.
  static const Map<String, List<String>> _bundledMedia = {
    'Frieren: Beyond Journey\'s End': [
      'assets/posters/frieren.jpg',
      'https://www.youtube.com/watch?v=ZEkwCGJ3o7M',
    ],
    'Jujutsu Kaisen': [
      'assets/posters/jujutsu_kaisen.jpg',
      'https://www.youtube.com/watch?v=4A_X-Dvl0ws',
    ],
    'Spy x Family': [
      'assets/posters/spy_x_family.jpg',
      'https://www.youtube.com/watch?v=ofXigq9aIpo',
    ],
    'Demon Slayer: Kimetsu no Yaiba': [
      'assets/posters/demon_slayer.jpg',
      'https://www.youtube.com/watch?v=6vMuWuWlW4I',
    ],
    'Attack on Titan': [
      'assets/posters/attack_on_titan.jpg',
      'https://www.youtube.com/watch?v=LHtdKWJdif4',
    ],
    'Oshi no Ko': [
      'assets/posters/oshi_no_ko.jpg',
      'https://www.youtube.com/watch?v=1yXa8MAmocQ',
    ],
    'Solo Leveling': [
      'assets/posters/solo_leveling.jpg',
      'https://www.youtube.com/watch?v=1kQwjK4rGYg',
    ],
    'Your Name': [
      'assets/posters/your_name.jpg',
      'https://www.youtube.com/watch?v=3KR8_igDs1Y',
    ],
  };

  /// Mengisi poster & trailer anime bawaan yang masih kosong (tanpa internet).
  Future<void> syncBundledMedia() async {
    if (kIsWeb) {
      await _webStore.syncBundledMedia(_bundledMedia, _seedUsers, _seedAnimes);
      Session.notifyDataChanged();
      return;
    }
    final db = await database;
    for (final entry in _bundledMedia.entries) {
      await db.update(
        'animes',
        {'gambar': entry.value[0]},
        where:
            "judul_anime = ? AND (gambar IS NULL OR gambar = '' OR gambar LIKE 'http%')",
        whereArgs: [entry.key],
      );
      await db.update(
        'animes',
        {'trailer': entry.value[1]},
        where:
            "judul_anime = ? AND (trailer IS NULL OR trailer = '' OR trailer = '-')",
        whereArgs: [entry.key],
      );
    }
    Session.notifyDataChanged();
  }

  /// Anime yang poster atau trailernya belum terisi.
  Future<List<Anime>> getAnimesMissingMedia() async {
    if (kIsWeb) {
      return _webStore.getAnimesMissingMedia(_seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'animes',
      where: "gambar IS NULL OR gambar = '' OR trailer IS NULL OR trailer = ''",
    );
    return rows.map(Anime.fromMap).toList();
  }

  /// Memperbarui poster dan trailer saja (tanpa mengubah data lain).
  Future<void> updateAnimeMedia(int id, {String? gambar, String? trailer}) async {
    if (kIsWeb) {
      await _webStore.updateAnimeMedia(
        id,
        _seedUsers,
        _seedAnimes,
        gambar: gambar,
        trailer: trailer,
      );
      return;
    }
    final db = await database;
    final values = <String, Object?>{
      'gambar': ?gambar,
      'trailer': ?trailer,
    };
    if (values.isEmpty) return;
    await db.update('animes', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAnime(int id) async {
    if (kIsWeb) {
      return _webStore.deleteAnime(id, _seedUsers, _seedAnimes);
    }
    final db = await database;
    return db.delete('animes', where: 'id = ?', whereArgs: [id]);
  }

  Future<Anime?> getAnimeById(int id) async {
    if (kIsWeb) {
      return _webStore.getAnimeById(id, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query('animes', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Anime.fromMap(rows.first);
  }

  /// Anime terbaru (dipakai halaman Home untuk "Trending Anime").
  Future<List<Anime>> getLatestAnimes({int? limit}) async {
    if (kIsWeb) {
      return _webStore.getLatestAnimes(_seedUsers, _seedAnimes, limit: limit);
    }
    final db = await database;
    final rows = await db.query('animes', orderBy: 'id DESC', limit: limit);
    return rows.map(Anime.fromMap).toList();
  }

  /// Anime diurutkan berdasarkan rating (dipakai untuk ranking).
  Future<List<Anime>> getTopRatedAnimes({String keyword = ''}) async {
    if (kIsWeb) {
      return _webStore.getTopRatedAnimes(keyword, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'animes',
      where: keyword.isEmpty
          ? null
          : 'judul_anime LIKE ? OR studio LIKE ? OR genre LIKE ?',
      whereArgs: keyword.isEmpty
          ? null
          : ['%$keyword%', '%$keyword%', '%$keyword%'],
      orderBy: 'rating DESC, judul_anime ASC',
    );
    return rows.map(Anime.fromMap).toList();
  }

  /// Anime yang paling banyak difavoritkan pengguna.
  Future<List<Anime>> getMostFavoritedAnimes() async {
    if (kIsWeb) {
      return _webStore.getMostFavoritedAnimes(_seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT a.*, COUNT(f.id) AS total_fav
      FROM animes a
      LEFT JOIN favorites f ON f.anime_id = a.id
      GROUP BY a.id
      ORDER BY total_fav DESC, a.rating DESC
    ''');
    return rows.map(Anime.fromMap).toList();
  }

  // ======================== FAVORITES ========================

  Future<bool> isFavorite(int userId, int animeId) async {
    if (kIsWeb) {
      return _webStore.isFavorite(userId, animeId, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'favorites',
      where: 'user_id = ? AND anime_id = ?',
      whereArgs: [userId, animeId],
    );
    return rows.isNotEmpty;
  }

  Future<void> addFavorite(int userId, int animeId) async {
    if (kIsWeb) {
      await _webStore.addFavorite(userId, animeId, _seedUsers, _seedAnimes);
      return;
    }
    final db = await database;
    await db.insert(
      'favorites',
      {'user_id': userId, 'anime_id': animeId},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFavorite(int userId, int animeId) async {
    if (kIsWeb) {
      await _webStore.removeFavorite(userId, animeId, _seedUsers, _seedAnimes);
      return;
    }
    final db = await database;
    await db.delete(
      'favorites',
      where: 'user_id = ? AND anime_id = ?',
      whereArgs: [userId, animeId],
    );
  }

  /// Menambah/menghapus favorit, mengembalikan status favorit terbaru.
  Future<bool> toggleFavorite(int userId, int animeId) async {
    if (await isFavorite(userId, animeId)) {
      await removeFavorite(userId, animeId);
      return false;
    }
    await addFavorite(userId, animeId);
    return true;
  }

  Future<List<Anime>> getFavorites(int userId) async {
    if (kIsWeb) {
      return _webStore.getFavorites(userId, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT a.* FROM animes a
      INNER JOIN favorites f ON f.anime_id = a.id
      WHERE f.user_id = ?
      ORDER BY f.id DESC
    ''',
      [userId],
    );
    return rows.map(Anime.fromMap).toList();
  }

  Future<Set<int>> getFavoriteIds(int userId) async {
    if (kIsWeb) {
      return _webStore.getFavoriteIds(userId, _seedUsers, _seedAnimes);
    }
    final db = await database;
    final rows = await db.query(
      'favorites',
      columns: ['anime_id'],
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((r) => r['anime_id'] as int).toSet();
  }
}
