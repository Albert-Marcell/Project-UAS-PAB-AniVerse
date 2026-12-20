import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_actions.dart';
import '../widgets/anime_card.dart';
import '../widgets/anime_poster.dart';

/// Halaman Home bergaya Crunchyroll desktop:
/// - Featured Hero sinematik tajam (#141519, sudut 2px)
/// - Section "| Trending Anime" dengan grid poster 2:3 bersih
class HomeScreen extends StatefulWidget {
  final VoidCallback onExplore;
  const HomeScreen({super.key, required this.onExplore});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Anime> _animes = [];
  Set<int> _favoriteIds = {};
  bool _loading = true;
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    Session.dataVersion.addListener(_load);
    _load();
    DatabaseHelper.instance.syncBundledMedia();
  }

  @override
  void dispose() {
    Session.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    final animes = await db.getLatestAnimes(limit: 8);
    final favs = await db.getFavoriteIds(Session.currentUser!.id!);
    if (!mounted) return;
    setState(() {
      _animes = animes;
      _favoriteIds = favs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width > 1150
        ? 5
        : width > 860
            ? 4
            : width > 560
                ? 3
                : 2;
    final hPad = width > 900 ? 32.0 : 16.0;

    return RefreshIndicator(
      color: AppColors.orange,
      backgroundColor: AppColors.surface,
      onRefresh: _load,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1380),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 0),
                  child: _buildHero(width > 760),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(hPad, 32, hPad, 16),
                  child: _sectionHeading('Trending Anime', '${_animes.length} Series'),
                ),
              ),
              if (_loading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.orange),
                  ),
                )
              else if (_animes.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'Belum ada anime.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else if (_isGridView)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 40),
                  sliver: SliverGrid.builder(
                    itemCount: _animes.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 22,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.52,
                    ),
                    itemBuilder: (context, index) {
                      final anime = _animes[index];
                      return AnimeCard(
                        anime: anime,
                        isFavorite: _favoriteIds.contains(anime.id),
                      );
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 40),
                  sliver: SliverList.separated(
                    itemCount: _animes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final anime = _animes[index];
                      return AnimeListTile(
                        anime: anime,
                        isFavorite: _favoriteIds.contains(anime.id),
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

  Widget _sectionHeading(String title, String trailing) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          color: AppColors.orange,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 12),
        // Tombol pengalih tampilan GridView ↔ ListView (sesuai proposal 3.3.1 c)
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => setState(() => _isGridView = true),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  color: _isGridView ? AppColors.orange : Colors.transparent,
                  child: Icon(
                    Icons.grid_view,
                    size: 16,
                    color: _isGridView ? Colors.black : AppColors.textMuted,
                  ),
                ),
              ),
              InkWell(
                onTap: () => setState(() => _isGridView = false),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  color: !_isGridView ? AppColors.orange : Colors.transparent,
                  child: Icon(
                    Icons.view_list,
                    size: 16,
                    color: !_isGridView ? Colors.black : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHero(bool isWide) {
    final featured = _animes.isNotEmpty ? _animes.first : null;
    final infoColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FEATURED SERIES',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: AppColors.orange,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          featured?.judulAnime ?? 'Watch Anime Beyond Reality',
          style: TextStyle(
            fontSize: isWide ? 34 : 24,
            height: 1.12,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        if (featured != null) ...[
          Row(
            children: [
              Flexible(
                child: Text(
                  'Sub | ${featured.episode} Eps • ${featured.studio} • ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Icon(Icons.star, size: 14, color: AppColors.orange),
              const SizedBox(width: 3),
              Text(
                featured.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Text(
          featured?.sinopsis ??
              'Jelajahi katalog anime pilihan, baca sinopsis lengkap, dan simpan daftar tontonan favoritmu.',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            height: 1.55,
            color: Color(0xFFD0D0D6),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: featured == null
                  ? null
                  : () => AnimeActions.openDetail(context, featured),
              icon: const Icon(Icons.play_arrow, size: 18),
              label: const Text('LIHAT DETAIL'),
            ),
            OutlinedButton.icon(
              onPressed: widget.onExplore,
              icon: const Icon(Icons.grid_view, size: 16),
              label: const Text('BROWSE ANIME'),
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.border),
      ),
      child: isWide && featured != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 7, child: infoColumn),
                const SizedBox(width: 32),
                SizedBox(
                  width: 185,
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: InkWell(
                      onTap: () => AnimeActions.openDetail(context, featured),
                      child: AnimePoster(
                        path: featured.gambar,
                        title: featured.judulAnime,
                        borderRadius: 2,
                      ),
                    ),
                  ),
                ),
              ],
            )
          : infoColumn,
    );
  }
}
