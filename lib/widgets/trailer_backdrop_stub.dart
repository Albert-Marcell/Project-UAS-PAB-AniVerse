import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'anime_poster.dart';

/// Fallback backdrop sinematik (poster blur + scrim gelap) untuk Android/iOS/Desktop.
Widget buildTrailerBackdrop({
  required String trailerUrl,
  required String posterPath,
  required String title,
  required bool muted,
  bool cinemaMode = false,
}) {
  return Stack(
    fit: StackFit.expand,
    children: [
      ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Transform.scale(
          scale: 1.08,
          child: AnimePoster(path: posterPath, title: title),
        ),
      ),
      AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        color: Colors.black.withValues(alpha: cinemaMode ? 0.2 : 0.62),
      ),
    ],
  );
}
