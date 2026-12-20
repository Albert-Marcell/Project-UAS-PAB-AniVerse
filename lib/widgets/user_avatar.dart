import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../theme/app_theme.dart';
import '../utils/platform_file_stub.dart'
    if (dart.library.io) '../utils/platform_file_io.dart';

/// Foto profil pengguna, atau inisial nama jika belum ada foto.
class UserAvatar extends StatelessWidget {
  final User user;
  final double radius;
  const UserAvatar({super.key, required this.user, this.radius = 22});

  ImageProvider? _resolveAvatar() {
    final avatar = user.avatar;
    if (avatar.isEmpty) return null;
    if (avatar.startsWith('data:image/')) {
      try {
        final base64Part = avatar.substring(avatar.indexOf(',') + 1);
        return MemoryImage(base64Decode(base64Part));
      } catch (_) {
        return null;
      }
    }
    if (avatar.startsWith('http') || avatar.startsWith('blob:')) {
      return NetworkImage(avatar);
    }
    if (avatar.startsWith('assets/')) {
      return AssetImage(avatar);
    }
    return localFileImageProvider(avatar);
  }

  @override
  Widget build(BuildContext context) {
    final provider = _resolveAvatar();
    final hasImage = provider != null;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppColors.gradient,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.surfaceLight,
        backgroundImage: provider,
        child: hasImage
            ? null
            : Text(
                user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                style: TextStyle(
                  fontSize: radius * 0.8,
                  fontWeight: FontWeight.bold,
                  color: AppColors.pinkSoft,
                ),
              ),
      ),
    );
  }
}
