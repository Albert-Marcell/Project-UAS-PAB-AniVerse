import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/anime.dart';
import '../services/jikan_service.dart';
import '../theme/app_theme.dart';
import '../widgets/anime_poster.dart';
import '../widgets/image_source_picker.dart';

/// Halaman Tambah Anime / Edit Anime (khusus admin).
///
/// Mode tambah dilengkapi fitur "Cari & Isi Otomatis via MyAnimeList"
/// yang mengambil data dari Jikan API lalu mengisi seluruh field form.
class AnimeFormScreen extends StatefulWidget {
  /// null = mode tambah, selain itu = mode edit.
  final Anime? anime;
  const AnimeFormScreen({super.key, this.anime});

  @override
  State<AnimeFormScreen> createState() => _AnimeFormScreenState();
}

class _AnimeFormScreenState extends State<AnimeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  final _judulController = TextEditingController();
  final _studioController = TextEditingController();
  final _genreController = TextEditingController();
  final _episodeController = TextEditingController();
  final _ratingController = TextEditingController();
  final _sinopsisController = TextEditingController();

  /// Path file lokal atau URL poster dari Jikan.
  String _poster = '';
  String _trailer = '';
  bool _searching = false;
  bool _saving = false;

  bool get _isEdit => widget.anime != null;

  @override
  void initState() {
    super.initState();
    final a = widget.anime;
    if (a != null) {
      _judulController.text = a.judulAnime;
      _studioController.text = a.studio;
      _genreController.text = a.genre;
      _episodeController.text = '${a.episode}';
      _ratingController.text = a.rating.toString();
      _sinopsisController.text = a.sinopsis;
      _poster = a.gambar;
      _trailer = a.trailer;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _judulController.dispose();
    _studioController.dispose();
    _genreController.dispose();
    _episodeController.dispose();
    _ratingController.dispose();
    _sinopsisController.dispose();
    super.dispose();
  }

  // ---------------- Auto-fill via Jikan API ----------------

  Future<void> _searchJikan() async {
    final keyword = _searchController.text.trim();
    if (keyword.isEmpty) {
      _snack('Masukkan judul anime yang ingin dicari.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _searching = true);
    try {
      final results = await JikanService.searchAnime(keyword);
      if (!mounted) return;
      if (results.isEmpty) {
        _snack('Anime "$keyword" tidak ditemukan di MyAnimeList.');
        return;
      }
      final chosen = results.length == 1
          ? results.first
          : await _chooseResult(results);
      if (chosen != null) _fillForm(chosen);
    } catch (e) {
      _snack('Gagal terhubung ke Jikan API. Periksa koneksi internet.\n$e');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<JikanAnime?> _chooseResult(List<JikanAnime> results) {
    return showModalBottomSheet<JikanAnime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, scrollController) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pilih anime yang sesuai',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: results.length,
                itemBuilder: (context, i) {
                  final r = results[i];
                  return ListTile(
                    leading: SizedBox(
                      width: 44,
                      height: 62,
                      child: AnimePoster(
                        path: r.imageUrl,
                        title: r.title,
                        borderRadius: 6,
                      ),
                    ),
                    title: Text(r.title),
                    subtitle: Text(
                      '${r.type}${r.year != null ? ' • ${r.year}' : ''} • '
                      '${r.episode} eps • ★ ${r.rating}',
                    ),
                    onTap: () => Navigator.pop(context, r),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _fillForm(JikanAnime a) {
    setState(() {
      _judulController.text = a.title;
      _studioController.text = a.studio.isEmpty ? '-' : a.studio;
      _genreController.text = a.genre.isEmpty ? '-' : a.genre;
      _episodeController.text = '${a.episode}';
      _ratingController.text = a.rating.toString();
      _sinopsisController.text = a.sinopsis;
      _poster = a.imageUrl;
      _trailer = a.trailerUrl.isEmpty ? '' : a.trailerUrl;
    });
    _snack('Form terisi otomatis dari MyAnimeList ✨');
  }

  // ---------------- Poster & simpan ----------------

  Future<void> _pickPoster() async {
    final path = await ImageSourcePicker.show(context, folder: 'posters');
    if (path != null) setState(() => _poster = path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    // Poster dari Jikan (URL) diunduh dan disimpan ke penyimpanan lokal.
    var gambar = _poster;
    if (gambar.startsWith('http')) {
      gambar = await JikanService.downloadPoster(gambar);
    }

    final anime = Anime(
      id: widget.anime?.id,
      judulAnime: _judulController.text.trim(),
      studio: _studioController.text.trim(),
      genre: _genreController.text.trim(),
      episode: int.parse(_episodeController.text.trim()),
      rating: double.parse(_ratingController.text.trim().replaceAll(',', '.')),
      sinopsis: _sinopsisController.text.trim(),
      gambar: gambar,
      trailer: _trailer,
      createdAt: widget.anime?.createdAt,
    );

    final db = DatabaseHelper.instance;
    if (_isEdit) {
      await db.updateAnime(anime);
    } else {
      await db.insertAnime(anime);
    }
    Session.notifyDataChanged();

    if (!mounted) return;
    _snack(_isEdit ? 'Perubahan berhasil disimpan' : 'Anime berhasil ditambahkan');
    Navigator.pop(context);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Anime' : 'Tambah Anime')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (!_isEdit) _buildAutoFillCard(),
                  if (!_isEdit) const SizedBox(height: 20),
                  _buildPosterPicker(),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _judulController,
                    decoration: const InputDecoration(
                      labelText: 'Judul Anime',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Judul anime wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _studioController,
                    decoration: const InputDecoration(
                      labelText: 'Studio',
                      prefixIcon: Icon(Icons.business),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Studio wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _genreController,
                    decoration: const InputDecoration(
                      labelText: 'Genre',
                      helperText: 'Pisahkan dengan koma, mis. Action, Fantasy',
                      prefixIcon: Icon(Icons.category),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Genre wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _episodeController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            labelText: 'Episode',
                            prefixIcon: Icon(Icons.video_library),
                          ),
                          validator: (v) => int.tryParse(v?.trim() ?? '') == null
                              ? 'Isi angka'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _ratingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Rating (0-10)',
                            prefixIcon: Icon(Icons.star),
                          ),
                          validator: (v) {
                            final r = double.tryParse(
                              (v ?? '').trim().replaceAll(',', '.'),
                            );
                            if (r == null) return 'Isi angka';
                            if (r < 0 || r > 10) return 'Rating 0 - 10';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _sinopsisController,
                    minLines: 4,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Sinopsis',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Anime'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAutoFillCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [
            AppColors.purple.withValues(alpha: 0.25),
            AppColors.pink.withValues(alpha: 0.15),
          ],
        ),
        border: Border.all(color: AppColors.pink.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: AppColors.pinkSoft),
              SizedBox(width: 8),
              Text(
                'Cari & Isi Otomatis via MyAnimeList',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _searchJikan(),
                  decoration: const InputDecoration(
                    hintText: 'Judul anime, mis. Naruto',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _searching ? null : _searchJikan,
                child: _searching
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Cari & Isi'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPosterPicker() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickPoster,
            child: Container(
              width: 160,
              height: 228,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.pink.withValues(alpha: 0.5)),
                color: AppColors.surface,
              ),
              child: _poster.isEmpty
                  ? const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate, size: 44, color: AppColors.pinkSoft),
                        SizedBox(height: 8),
                        Text('Unggah Poster', style: TextStyle(color: AppColors.textMuted)),
                      ],
                    )
                  : AnimePoster(
                      path: _poster,
                      title: _judulController.text,
                      borderRadius: 15,
                    ),
            ),
          ),
          TextButton.icon(
            onPressed: _pickPoster,
            icon: const Icon(Icons.photo_camera),
            label: Text(_poster.isEmpty
                ? 'Pilih poster'
                : (_isEdit ? 'Ganti poster (opsional)' : 'Ganti poster')),
          ),
        ],
      ),
    );
  }
}
