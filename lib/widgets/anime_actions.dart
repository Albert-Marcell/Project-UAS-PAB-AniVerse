import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../screens/anime_detail_screen.dart';
import '../screens/anime_form_screen.dart';
import '../theme/app_theme.dart';

/// Kumpulan aksi yang dipakai berulang di beberapa halaman.
class AnimeActions {
  /// Navigasi ke halaman detail (Navigator.push + MaterialPageRoute).
  static Future<void> openDetail(BuildContext context, Anime anime) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AnimeDetailScreen(animeId: anime.id!)),
    );
  }

  static Future<void> openForm(BuildContext context, {Anime? anime}) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AnimeFormScreen(anime: anime)),
    );
  }

  static Future<bool> toggleFavorite(BuildContext context, Anime anime) async {
    final user = Session.currentUser!;
    final isFav = await DatabaseHelper.instance.toggleFavorite(user.id!, anime.id!);
    Session.notifyDataChanged();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              isFav
                  ? '❤ ${anime.judulAnime} ditambahkan ke favorit'
                  : '${anime.judulAnime} dihapus dari favorit',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
    return isFav;
  }

  /// Konfirmasi lalu hapus anime. Mengembalikan true jika terhapus.
  static Future<bool> confirmDelete(BuildContext context, Anime anime) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Hapus Anime'),
        content: Text('Yakin ingin menghapus "${anime.judulAnime}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    await DatabaseHelper.instance.deleteAnime(anime.id!);
    Session.notifyDataChanged();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${anime.judulAnime} berhasil dihapus')),
      );
    }
    return true;
  }

  /// Menu aksi cepat (muncul saat kartu anime ditekan lama).
  static Future<void> showQuickActions(
    BuildContext context,
    Anime anime, {
    required bool isFavorite,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
              child: Text(
                anime.judulAnime,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${anime.studio} • ${anime.genre}',
                style: const TextStyle(color: AppColors.textMuted),
              ),
            ),
            if (anime.sinopsis.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Text(
                  anime.sinopsis,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Detail'),
              onTap: () {
                Navigator.pop(sheetContext);
                openDetail(context, anime);
              },
            ),
            ListTile(
              leading: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: AppColors.pink,
              ),
              title: Text(isFavorite ? 'Hapus dari Favorit' : 'Tambah ke Favorit'),
              onTap: () {
                Navigator.pop(sheetContext);
                toggleFavorite(context, anime);
              },
            ),
            if (Session.isAdmin) ...[
              ListTile(
                leading: const Icon(Icons.edit, color: AppColors.gold),
                title: const Text('Edit'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  openForm(context, anime: anime);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text('Hapus'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  confirmDelete(context, anime);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
