import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'database_helper.dart';

/// Mengelola sesi login menggunakan SharedPreferences
/// (materi Penyimpanan Data Lokal: key-value `isSignIn`).
class Session {
  Session._();

  static const _keyIsSignIn = 'isSignIn';
  static const _keyUserId = 'userId';
  static const _keyRememberedEmail = 'rememberedEmail';
  static const keyProfileImagePath = 'profile_image_path';

  /// Pengguna yang sedang login.
  static User? currentUser;

  /// Berubah setiap kali data anime/favorit/user diubah, sehingga
  /// halaman lain bisa memuat ulang datanya.
  static final ValueNotifier<int> dataVersion = ValueNotifier(0);

  static void notifyDataChanged() => dataVersion.value++;

  static bool get isAdmin => currentUser?.isAdmin ?? false;

  /// Dipanggil saat aplikasi dibuka: cek apakah masih ada sesi tersimpan.
  static Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final isSignIn = prefs.getBool(_keyIsSignIn) ?? false;
    final userId = prefs.getInt(_keyUserId);
    if (!isSignIn || userId == null) return false;
    currentUser = await DatabaseHelper.instance.getUserById(userId);
    return currentUser != null;
  }

  static Future<void> signIn(User user, {bool remember = false}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignIn, true);
    await prefs.setInt(_keyUserId, user.id!);
    if (remember) {
      await prefs.setString(_keyRememberedEmail, user.email);
    } else {
      await prefs.remove(_keyRememberedEmail);
    }
    currentUser = user;
  }

  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsSignIn, false);
    await prefs.remove(_keyUserId);
    currentUser = null;
  }

  static Future<String?> rememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyRememberedEmail);
  }

  /// Memuat ulang data pengguna yang sedang login dari database.
  static Future<void> refreshUser() async {
    final id = currentUser?.id;
    if (id == null) return;
    currentUser = await DatabaseHelper.instance.getUserById(id);
  }
}
