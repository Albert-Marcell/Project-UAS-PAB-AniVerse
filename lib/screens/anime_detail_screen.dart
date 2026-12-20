import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_actions.dart';
import '../widgets/anime_poster.dart';
import '../widgets/trailer_backdrop_stub.dart'
    if (dart.library.js_interop) '../widgets/trailer_backdrop_web.dart';

/// Halaman Detail Anime bergaya tajam Crunchyroll dengan background
/// video trailer YouTube (Web) / poster blur sinematik (Android/Desktop).
class AnimeDetailScreen extends StatefulWidget {
  final int animeId;
  const AnimeDetailScreen({super.key, required this.animeId});

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  Anime? _anime;
  bool _isFavorite = false;
  bool _loading = true;
  bool _muted = true;
  bool _cinemaMode = false;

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
    final db = DatabaseHelper.instance;
    final anime = await db.getAnimeById(widget.animeId);
    final fav = await db.isFavorite(Session.currentUser!.id!, widget.animeId);
    if (!mounted) return;
    setState(() {
      _anime = anime;
      _isFavorite = fav;
      _loading = false;
    });
  }

  Future<void> _toggleFavorite() async {
    final fav = await AnimeActions.toggleFavorite(context, _anime!);
    if (!mounted) return;
    setState(() => _isFavorite = fav);
  }

  Future<void> _openTrailer() async {
    final anime = _anime!;
    if (!anime.hasTrailer) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trailer anime ini belum tersedia.')),
      );
      return;
    }
    final ok = await launchUrl(
      Uri.parse(anime.trailer),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka trailer.')),
      );
    }
  }

  Future<void> _delete() async {
    final deleted = await AnimeActions.confirmDelete(context, _anime!);
    if (deleted && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.orange),
        ),
      );
    }
    final anime = _anime;
    if (anime == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Anime')),
        body: const Center(child: Text('Anime tidak ditemukan.')),
      );
    }

    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 820;

    final posterWidget = AspectRatio(
      aspectRatio: 2 / 3,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: AnimePoster(
          path: anime.gambar,
          title: anime.judulAnime,
          borderRadius: 2,
        ),
      ),
    );

    final detailsWidget = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _tag(anime.studio, highlight: true),
            for (final g in anime.genreList) _tag(g),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          anime.judulAnime,
          style: TextStyle(
            fontSize: isWide ? 36 : 26,
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            height: 1.15,
            letterSpacing: -0.4,
            shadows: const [
              Shadow(color: Colors.black87, blurRadius: 12, offset: Offset(0, 2)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _statBox(
                Icons.star,
                AppColors.orange,
                anime.rating.toStringAsFixed(1),
                'RATING',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _statBox(
                Icons.video_library_outlined,
                AppColors.textPrimary,
                '${anime.episode}',
                'EPISODE',
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (anime.hasTrailer)
              ElevatedButton.icon(
                onPressed: _openTrailer,
                icon: const Icon(Icons.play_arrow, size: 18),
                label: const Text('TONTON TRAILER'),
              ),
            OutlinedButton.icon(
              onPressed: _toggleFavorite,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surface.withValues(alpha: 0.85),
                foregroundColor:
                    _isFavorite ? AppColors.orange : AppColors.textPrimary,
                side: BorderSide(
                  color: _isFavorite ? AppColors.orange : AppColors.border,
                ),
              ),
              icon: Icon(
                _isFavorite ? Icons.favorite : Icons.favorite_border,
                size: 18,
              ),
              label: Text(
                _isFavorite ? 'TERSIMPAN DI FAVORIT' : 'TAMBAH KE FAVORIT',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Container(width: 4, height: 18, color: AppColors.orange),
            const SizedBox(width: 8),
            const Text(
              'Sinopsis',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          anime.sinopsis.isEmpty ? 'Belum ada sinopsis.' : anime.sinopsis,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.65,
            color: Color(0xFFF4F4F5),
            shadows: [
              Shadow(color: Colors.black87, blurRadius: 8, offset: Offset(0, 1)),
            ],
          ),
        ),
        if (Session.isAdmin) ...[
          const SizedBox(height: 28),
          const Divider(color: AppColors.border),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => AnimeActions.openForm(context, anime: anime),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface.withValues(alpha: 0.85),
                  ),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('EDIT ANIME'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _delete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('HAPUS ANIME'),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(anime.judulAnime, overflow: TextOverflow.ellipsis),
        actions: [
          if (kIsWeb && anime.hasTrailer) ...[
            IconButton(
              tooltip: _cinemaMode
                  ? 'Tampilkan detail anime'
                  : 'Mode Fokus Trailer (sembunyikan UI)',
              onPressed: () => setState(() => _cinemaMode = !_cinemaMode),
              icon: Icon(
                _cinemaMode ? Icons.visibility : Icons.theaters_outlined,
                color: _cinemaMode ? AppColors.orange : AppColors.textPrimary,
              ),
            ),
            IconButton(
              tooltip: _muted ? 'Nyalakan suara trailer' : 'Bisukan trailer',
              onPressed: () => setState(() => _muted = !_muted),
              icon: Icon(
                _muted ? Icons.volume_off : Icons.volume_up,
                color: _muted ? AppColors.textMuted : AppColors.orange,
              ),
            ),
          ],
          IconButton(
            tooltip: _isFavorite ? 'Hapus dari favorit' : 'Tambah ke favorit',
            onPressed: _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.orange : AppColors.textPrimary,
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Trailer YouTube (Web) / Poster Blur (Mobile & Desktop)
          buildTrailerBackdrop(
            trailerUrl: anime.trailer,
            posterPath: anime.gambar,
            title: anime.judulAnime,
            muted: _muted,
            cinemaMode: _cinemaMode,
          ),
          // Konten Detail di atas backdrop (otomatis fade out saat Mode Fokus Trailer)
          AnimatedOpacity(
            opacity: _cinemaMode ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 250),
            child: IgnorePointer(
              ignoring: _cinemaMode,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 16,
                  vertical: 28,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 300, child: posterWidget),
                              const SizedBox(width: 36),
                              Expanded(child: detailsWidget),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Center(
                                child: SizedBox(width: 240, child: posterWidget),
                              ),
                              const SizedBox(height: 24),
                              detailsWidget,
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, {bool highlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.orange.withValues(alpha: 0.2)
            : AppColors.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: highlight ? AppColors.orange : AppColors.border,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: highlight ? AppColors.orange : AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _statBox(IconData icon, Color color, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
