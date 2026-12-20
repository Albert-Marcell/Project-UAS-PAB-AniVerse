import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Latar belakang hitam pekat minimalis bergaya Crunchyroll (tanpa animasi kelopak/gradasi ungu).
class SakuraBackground extends StatelessWidget {
  final Widget child;
  const SakuraBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: child,
    );
  }
}
