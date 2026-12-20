import 'package:material_ui/material_ui.dart';

import '../models/anime.dart';
import '../theme/app_theme.dart';
import 'anime_actions.dart';
import 'anime_poster.dart';

/// Kartu anime bergaya desktop resmi Crunchyroll:
/// - Poster 2:3 tajam (radius 2px), bersih tanpa teks/badge menumpuk di atas gambar.
/// - Judul (maks. 2 baris) & metadata 1 baris ("Sub | 28 Eps • ★ 9.3") di BAWAH poster.
/// - Hover overlay gelap transparan menampilkan judul, rating, sinopsis 3 baris,
///   tombol oranye "Lihat Detail", dan tombol bookmark/favorit.
class AnimeCard extends StatefulWidget {
  final Anime anime;
  final bool isFavorite;
  final int? rank;
  final bool showDetailButton;

  const AnimeCard({
    super.key,
    required this.anime,
    this.isFavorite = false,
    this.rank,
    this.showDetailButton = false,
  });

  @override
  State<AnimeCard> createState() => _AnimeCardState();
}

class _AnimeCardState extends State<AnimeCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final anime = widget.anime;
    final isFav = widget.isFavorite;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => AnimeActions.openDetail(context, anime),
        onDoubleTap: () => AnimeActions.toggleFavorite(context, anime),
        onLongPress: () => AnimeActions.showQuickActions(
          context,
          anime,
          isFavorite: isFav,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          color: _hovered ? AppColors.surface : Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Poster 2:3 bersih, tajam (2px)
              AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimePoster(
                        path: anime.gambar,
                        title: anime.judulAnime,
                        borderRadius: 2,
                      ),
                      // Crunchyroll Hover Overlay
                      AnimatedOpacity(
                        opacity: _hovered ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 180),
                        child: IgnorePointer(
                          ignoring: !_hovered,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            color: Colors.black.withValues(alpha: 0.84),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  anime.judulAnime,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      size: 13,
                                      color: AppColors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      anime.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${anime.episode} Eps',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Text(
                                    anime.sinopsis.isEmpty
                                        ? 'Lihat informasi lengkap anime ini.'
                                        : anime.sinopsis,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFFD4D4D8),
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: SizedBox(
                                        height: 32,
                                        child: ElevatedButton(
                                          onPressed: () =>
                                              AnimeActions.openDetail(
                                                context,
                                                anime,
                                              ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.orange,
                                            foregroundColor: Colors.black,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                            ),
                                            minimumSize: const Size(0, 32),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                            textStyle: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          child: const Text('Lihat Detail'),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () => AnimeActions.toggleFavorite(
                                        context,
                                        anime,
                                      ),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: isFav
                                                ? AppColors.orange
                                                : AppColors.border,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                        child: Icon(
                                          isFav
                                              ? Icons.bookmark
                                              : Icons.bookmark_border,
                                          size: 16,
                                          color: isFav
                                              ? AppColors.orange
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Info di BAWAH poster (judul maks 2 baris + metadata 1 baris)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      anime.judulAnime,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Sub | ${anime.episode} Eps • ',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.star,
                                size: 12.5,
                                color: AppColors.orange,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                anime.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () =>
                              AnimeActions.toggleFavorite(context, anime),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              isFav ? Icons.bookmark : Icons.bookmark_border,
                              size: 16,
                              color: isFav
                                  ? AppColors.orange
                                  : AppColors.textMuted,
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
      ),
    );
  }
}

/// Baris anime vertikal tajam bergaya Crunchyroll untuk mode ListView (Home & Pencarian).
class AnimeListTile extends StatelessWidget {
  final Anime anime;
  final bool isFavorite;

  const AnimeListTile({
    super.key,
    required this.anime,
    this.isFavorite = false,
  });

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
        onLongPress: () => AnimeActions.showQuickActions(
          context,
          anime,
          isFavorite: isFavorite,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 64,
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      anime.genre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          'Sub | ${anime.episode} Eps • ${anime.studio} • ',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const Icon(
                          Icons.star,
                          size: 13,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          anime.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (anime.sinopsis.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        anime.sinopsis,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan favorit',
                onPressed: () => AnimeActions.toggleFavorite(context, anime),
                icon: Icon(
                  isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: isFavorite ? AppColors.orange : AppColors.textMuted,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
