import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'anime_poster.dart';

String? _extractYouTubeId(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  if (uri.host.contains('youtu.be')) {
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
  }
  if (uri.host.contains('youtube.com')) {
    final v = uri.queryParameters['v'];
    if (v != null && v.isNotEmpty) return v;
    final idx = uri.pathSegments.indexOf('embed');
    if (idx != -1 && idx + 1 < uri.pathSegments.length) {
      return uri.pathSegments[idx + 1];
    }
  }
  return null;
}

/// Backdrop video trailer YouTube autoplay & loop khusus untuk Flutter Web.
/// Opacity scrim dibuat ringan agar video trailer terlihat jernih, dan makin
/// transparan saat Mode Fokus Trailer (`cinemaMode`) diaktifkan.
Widget buildTrailerBackdrop({
  required String trailerUrl,
  required String posterPath,
  required String title,
  required bool muted,
  bool cinemaMode = false,
}) {
  final videoId = _extractYouTubeId(trailerUrl);
  if (videoId == null || videoId.isEmpty) {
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
        Container(color: Colors.black.withValues(alpha: 0.65)),
      ],
    );
  }

  final muteFlag = muted ? 1 : 0;
  final embedUrl =
      'https://www.youtube.com/embed/$videoId'
      '?autoplay=1&mute=$muteFlag&loop=1&playlist=$videoId'
      '&controls=0&showinfo=0&rel=0&modestbranding=1&playsinline=1&iv_load_policy=3';

  return Stack(
    fit: StackFit.expand,
    children: [
      // Poster blur di belakang iframe saat video sedang buffering
      ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Transform.scale(
          scale: 1.08,
          child: AnimePoster(path: posterPath, title: title),
        ),
      ),
      // Full-bleed YouTube iframe (16:9 cover, pointer-events: none)
      ClipRect(
        child: OverflowBox(
          alignment: Alignment.center,
          minWidth: 0,
          minHeight: 0,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: LayoutBuilder(
            builder: (context, _) {
              final size = MediaQuery.sizeOf(context);
              const aspect = 16 / 9;
              double w = size.width;
              double h = w / aspect;
              if (h < size.height) {
                h = size.height;
                w = h * aspect;
              }
              w *= 1.12;
              h *= 1.12;
              return SizedBox(
                width: w,
                height: h,
                child: HtmlElementView.fromTagName(
                  key: ValueKey('yt_${videoId}_$muteFlag'),
                  tagName: 'iframe',
                  onElementCreated: (element) {
                    final iframe = element as web.HTMLIFrameElement;
                    iframe.src = embedUrl;
                    iframe.style.border = 'none';
                    iframe.style.width = '100%';
                    iframe.style.height = '100%';
                    iframe.style.pointerEvents = 'none';
                    iframe.allow =
                        'autoplay; encrypted-media; picture-in-picture';
                  },
                ),
              );
            },
          ),
        ),
      ),
      // Scrim ringan agar video trailer terlihat jauh lebih jelas & hidup
      AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: cinemaMode
                ? [
                    Colors.black.withValues(alpha: 0.05),
                    Colors.black.withValues(alpha: 0.08),
                    Colors.black.withValues(alpha: 0.25),
                  ]
                : [
                    Colors.black.withValues(alpha: 0.22),
                    Colors.black.withValues(alpha: 0.40),
                    Colors.black.withValues(alpha: 0.78),
                  ],
          ),
        ),
      ),
    ],
  );
}
