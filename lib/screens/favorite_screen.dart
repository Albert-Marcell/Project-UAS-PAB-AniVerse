import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_actions.dart';
import '../widgets/anime_poster.dart';

/// Halaman Favorit bergaya tajam Crunchyroll.
class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  List<Anime> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Session.dataVersion.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    Session.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final favs = await DatabaseHelper.instance.getFavorites(
      Session.currentUser!.id!,
    );
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _loading = false;
    });
  }

  Future<void> _remove(Anime anime) async {
    await DatabaseHelper.instance.removeFavorite(
      Session.currentUser!.id!,
      anime.id!,
    );
    Session.notifyDataChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${anime.judulAnime} dihapus dari favorit'),
          action: SnackBarAction(
            label: 'Batal',
            textColor: AppColors.orange,
            onPressed: () async {
              await DatabaseHelper.instance.addFavorite(
                Session.currentUser!.id!,
                anime.id!,
              );
              Session.notifyDataChanged();
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width > 900 ? 32.0 : 16.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 16),
                      child: Row(
                        children: [
                          Container(width: 4, height: 22, color: AppColors.orange),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Favorite Anime',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${_favorites.length} Tersimpan',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _favorites.isEmpty
                          ? const _EmptyFavorites()
                          : ListView.separated(
                              padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 32),
                              itemCount: _favorites.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final anime = _favorites[index];
                                return Dismissible(
                                  key: ValueKey(anime.id),
                                  direction: DismissDirection.endToStart,
                                  onDismissed: (_) {
                                    setState(() => _favorites.removeAt(index));
                                    _remove(anime);
                                  },
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 24),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFDC2626),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.white,
                                    ),
                                  ),
                                  child: _FavoriteTile(
                                    anime: anime,
                                    onRemove: () => _remove(anime),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Anime anime;
  final VoidCallback onRemove;
  const _FavoriteTile({required this.anime, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(2),
      ),
      child: InkWell(
        onTap: () => AnimeActions.openDetail(context, anime),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 84,
                child: AspectRatio(
                  aspectRatio: 2 / 3,
                  child: AnimePoster(
                    path: anime.gambar,
                    title: anime.judulAnime,
                    borderRadius: 2,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.judulAnime,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${anime.studio} • ${anime.genre}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      anime.sinopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 14, color: AppColors.orange),
                        const SizedBox(width: 4),
                        Text(
                          anime.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Sub | ${anime.episode} Eps',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => AnimeActions.openDetail(context, anime),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text('Lihat Detail'),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: onRemove,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textMuted,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          icon: const Icon(Icons.bookmark_remove_outlined, size: 17),
                          label: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border, size: 48, color: AppColors.orange),
              SizedBox(height: 12),
              Text(
                'Belum ada anime favorit',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Klik ikon bookmark pada kartu anime atau halaman detail untuk menyimpannya di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted, height: 1.45),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
