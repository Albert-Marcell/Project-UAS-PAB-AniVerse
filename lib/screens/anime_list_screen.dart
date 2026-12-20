import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_actions.dart';
import '../widgets/anime_card.dart';

/// Halaman Browse / List Anime bergaya desktop Crunchyroll:
/// - Pencarian real-time terhubung dengan Top Header Bar + filter genre tajam.
/// - Judul section menggunakan garis aksen oranye vertikal (tanpa emoji/piala).
/// - Kartu 2:3 bersih tanpa badge nomor peringkat di atas poster.
class AnimeListScreen extends StatefulWidget {
  final String searchQuery;
  final VoidCallback? onClearSearch;

  const AnimeListScreen({
    super.key,
    this.searchQuery = '',
    this.onClearSearch,
  });

  @override
  State<AnimeListScreen> createState() => _AnimeListScreenState();
}

class _AnimeListScreenState extends State<AnimeListScreen> {
  static const _genres = [
    'Semua',
    'Action',
    'Adventure',
    'Comedy',
    'Drama',
    'Fantasy',
    'Romance',
    'Supernatural',
  ];

  String _selectedGenre = 'Semua';
  List<Anime> _topRated = [];
  List<Anime> _recent = [];
  List<Anime> _trending = [];
  Set<int> _favoriteIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Session.dataVersion.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(covariant AnimeListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchQuery != widget.searchQuery) {
      _load();
    }
  }

  @override
  void dispose() {
    Session.dataVersion.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final db = DatabaseHelper.instance;
    final keyword = widget.searchQuery.trim();
    final topRated = await db.getTopRatedAnimes(keyword: keyword);
    final recent = await db.getLatestAnimes();
    final trending = await db.getMostFavoritedAnimes();
    final favs = await db.getFavoriteIds(Session.currentUser!.id!);
    if (!mounted) return;
    setState(() {
      _topRated = topRated;
      _recent = recent;
      _trending = trending;
      _favoriteIds = favs;
      _loading = false;
    });
  }

  List<Anime> _applyGenre(List<Anime> list) {
    if (_selectedGenre == 'Semua') return list;
    final g = _selectedGenre.toLowerCase();
    return list.where((a) => a.genre.toLowerCase().contains(g)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final hPad = width > 900 ? 32.0 : 16.0;
    final columns = width > 1150
        ? 5
        : width > 860
            ? 4
            : width > 560
                ? 3
                : 2;

    final searching = widget.searchQuery.trim().isNotEmpty;
    final filteringGenre = _selectedGenre != 'Semua';
    final filteredTop = _applyGenre(_topRated);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: Session.isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => AnimeActions.openForm(context),
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.add),
              label: const Text(
                'Tambah Anime',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            )
          : null,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.orange),
            )
          : RefreshIndicator(
              color: AppColors.orange,
              backgroundColor: AppColors.surface,
              onRefresh: _load,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1380),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 90),
                    children: [
                      // Bar Filter Genre tajam (tanpa pill membulat)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final genre in _genres)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _selectedGenre = genre),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _selectedGenre == genre
                                          ? AppColors.orange
                                          : AppColors.surface,
                                      border: Border.all(
                                        color: _selectedGenre == genre
                                            ? AppColors.orange
                                            : AppColors.border,
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: Text(
                                      genre,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _selectedGenre == genre
                                            ? Colors.black
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (searching && widget.onClearSearch != null)
                              TextButton.icon(
                                onPressed: widget.onClearSearch,
                                icon: const Icon(Icons.close, size: 15),
                                label: Text('Reset "${widget.searchQuery}"'),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      if (searching || filteringGenre)
                        _buildListSection(
                          searching
                              ? 'Hasil Pencarian: "${widget.searchQuery}"'
                              : 'Genre: $_selectedGenre',
                          filteredTop,
                        )
                      else ...[
                        _buildGridSection(
                          'Top Anime Series',
                          filteredTop,
                          columns: columns,
                        ),
                        const SizedBox(height: 36),
                        _buildGridSection(
                          'Recent Added',
                          _recent,
                          columns: columns,
                        ),
                        const SizedBox(height: 36),
                        _buildGridSection(
                          'Top Trending',
                          _trending,
                          columns: columns,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// Hasil pencarian / filter genre dalam bentuk ListView vertikal (sesuai proposal 3.3.3 c).
  Widget _buildListSection(String title, List<Anime> animes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 4, height: 22, color: AppColors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            Text(
              '${animes.length} Series',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (animes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(2),
            ),
            child: const Center(
              child: Text(
                'Anime tidak ditemukan',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: animes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final anime = animes[index];
              return AnimeListTile(
                anime: anime,
                isFavorite: _favoriteIds.contains(anime.id),
              );
            },
          ),
      ],
    );
  }

  Widget _buildGridSection(
    String title,
    List<Anime> animes, {
    required int columns,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 4, height: 22, color: AppColors.orange),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            Text(
              '${animes.length} Series',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (animes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(2),
            ),
            child: const Center(
              child: Text(
                'Anime tidak ditemukan.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: animes.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisSpacing: 22,
              crossAxisSpacing: 16,
              childAspectRatio: 0.52,
            ),
            itemBuilder: (context, index) {
              final anime = animes[index];
              return AnimeCard(
                anime: anime,
                isFavorite: _favoriteIds.contains(anime.id),
              );
            },
          ),
      ],
    );
  }
}
