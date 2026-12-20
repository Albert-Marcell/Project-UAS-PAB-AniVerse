import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/platform_file_stub.dart'
    if (dart.library.io) '../utils/platform_file_io.dart';

/// Integrasi Kamera dan Gambar (image_picker).
///
/// Menampilkan Modal Bottom Sheet berisi pilihan sumber gambar
/// (Gallery / Camera), lalu menyalin gambar ke folder aplikasi agar
/// tetap tersedia. Mengembalikan path file, atau null jika dibatalkan.
class ImageSourcePicker {
  static final _picker = ImagePicker();

  static Future<String?> show(BuildContext context, {String folder = 'images'}) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return null;

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: kIsWeb ? 800 : 1200,
        imageQuality: kIsWeb ? 75 : 85,
      );
      if (picked == null) return null;
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        final mime = picked.mimeType ?? 'image/jpeg';
        return 'data:$mime;base64,${base64Encode(bytes)}';
      }
      return await copyFileToAppDir(
        picked.path,
        subFolder: 'aniverse_$folder',
        prefix: 'img',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Kamera tidak tersedia di perangkat ini. Gunakan Gallery.'
                  : 'Gagal memilih gambar: $e',
            ),
          ),
        );
      }
      return null;
    }
  }
}
