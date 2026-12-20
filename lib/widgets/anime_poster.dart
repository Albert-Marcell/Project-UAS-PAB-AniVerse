import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/platform_file_stub.dart'
    if (dart.library.io) '../utils/platform_file_io.dart';

/// Menampilkan poster anime dari file lokal, URL, atau placeholder.
class AnimePoster extends StatelessWidget {
  final String path;
  final String title;
  final BoxFit fit;
  final double borderRadius;

  const AnimePoster({
    super.key,
    required this.path,
    required this.title,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (path.startsWith('assets/')) {
      image = Image.asset(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    } else if (path.startsWith('data:image/')) {
      try {
        final base64Part = path.substring(path.indexOf(',') + 1);
        image = Image.memory(
          base64Decode(base64Part),
          fit: fit,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      } catch (_) {
        image = _placeholder();
      }
    } else if (path.startsWith('http') || path.startsWith('blob:')) {
      image = Image.network(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Container(
                color: AppColors.surfaceLight,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
      );
    } else {
      image = buildLocalFileImage(
            path,
            fit: fit,
            errorBuilder: (_, _, _) => _placeholder(),
          ) ??
          _placeholder();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: image,
    );
  }

  /// Poster pengganti berupa gradien dengan inisial judul anime.
  Widget _placeholder() {
    final words = title.trim().split(RegExp(r'\s+'));
    final initials = words
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    final hue = (title.hashCode % 360).abs().toDouble();
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HSLColor.fromAHSL(1, hue, 0.55, 0.45).toColor(),
            AppColors.surface,
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: const TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w900,
          color: Colors.white70,
          letterSpacing: 2,
        ),
      ),
    );
  }
}
