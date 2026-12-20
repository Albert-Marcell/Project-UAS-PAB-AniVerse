import 'package:material_ui/material_ui.dart';

import '../data/session.dart';
import '../theme/app_theme.dart';
import 'admin_users_screen.dart';
import 'anime_list_screen.dart';
import 'favorite_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Halaman utama bergaya Desktop Web Crunchyroll:
/// - Navigasi dipindah sepenuhnya ke Top Header Bar (#141519, sticky top).
/// - Desktop (>= 820px): satu baris 60px penuh (logo, menu, search, profil).
/// - Mobile (< 820px): header atas + sub-nav horizontal di bawahnya agar semua
///   tab tetap terlihat utuh tanpa terpotong.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  bool _mobileSearchOpen = false;

  void _goTo(int index) => setState(() => _currentIndex = index);

  void _onSearchChanged(String value) {
    setState(() {
      if (value.trim().isNotEmpty && _currentIndex != 1) {
        _currentIndex = 1;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Session.isAdmin;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 820;

    final pages = <Widget>[
      HomeScreen(onExplore: () => _goTo(1)),
      AnimeListScreen(
        searchQuery: _searchController.text,
        onClearSearch: () {
          _searchController.clear();
          setState(() {});
        },
      ),
      const FavoriteScreen(),
      if (isAdmin) const AdminUsersScreen(),
      ProfileScreen(onProfileChanged: () => setState(() {})),
    ];

    final profileIndex = pages.length - 1;
    final index = _currentIndex.clamp(0, pages.length - 1);

    final navEntries = <(String, int)>[
      ('Home', 0),
      ('Anime', 1),
      ('Favorit', 2),
      if (isAdmin) ('Kelola User', 3),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Sticky Top Header Bar (#141519)
            Container(
              height: isWide ? 60 : 54,
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: isWide ? AppColors.border : Colors.transparent,
                  ),
                ),
              ),
              padding: EdgeInsets.symmetric(horizontal: isWide ? 28 : 14),
              child: Row(
                children: [
                  // Logo tegas oranye "aniverse"
                  InkWell(
                    onTap: () => _goTo(0),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'aniverse',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppColors.orange,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                  ),

                  if (isWide) ...[
                    const SizedBox(width: 28),
                    // Menu navigasi horizontal (Desktop)
                    Expanded(
                      child: Row(
                        children: [
                          for (final entry in navEntries)
                            _TopNavItem(
                              label: entry.$1,
                              active: index == entry.$2,
                              height: 60,
                              onTap: () => _goTo(entry.$2),
                            ),
                        ],
                      ),
                    ),
                    // Kolom pencarian minimalis tajam
                    SizedBox(
                      width: 230,
                      height: 36,
                      child: TextField(
                        controller: _searchController,
                        onChanged: _onSearchChanged,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari anime, studio, genre...',
                          hintStyle: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 10,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 17,
                            color: AppColors.textMuted,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.textMuted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.background,
                          border: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(2)),
                            borderSide: BorderSide(color: AppColors.orange),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    const Spacer(),
                    IconButton(
                      tooltip: 'Cari Anime',
                      onPressed: () => setState(
                        () => _mobileSearchOpen = !_mobileSearchOpen,
                      ),
                      icon: Icon(
                        _mobileSearchOpen ? Icons.close : Icons.search,
                        size: 20,
                        color: _mobileSearchOpen
                            ? AppColors.orange
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],

                  const SizedBox(width: 8),

                  // Tombol Profil di ujung kanan
                  InkWell(
                    onTap: () => _goTo(profileIndex),
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: index == profileIndex
                            ? AppColors.orange.withValues(alpha: 0.14)
                            : Colors.transparent,
                        border: Border.all(
                          color: index == profileIndex
                              ? AppColors.orange
                              : AppColors.border,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 17,
                            color: index == profileIndex
                                ? AppColors.orange
                                : AppColors.textPrimary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Profil',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: index == profileIndex
                                  ? AppColors.orange
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Sub-nav horizontal khusus mobile (semua tab terlihat penuh)
            if (!isWide)
              Container(
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    for (final entry in navEntries)
                      Expanded(
                        child: _TopNavItem(
                          label: entry.$1,
                          active: index == entry.$2,
                          height: 42,
                          onTap: () => _goTo(entry.$2),
                        ),
                      ),
                  ],
                ),
              ),

            // Search bar expandable khusus layar sempit (mobile)
            if (!isWide && _mobileSearchOpen)
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: SizedBox(
                  height: 38,
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: _onSearchChanged,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Cari judul, studio, atau genre...',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                      prefixIcon: const Icon(Icons.search, size: 17),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                  ),
                ),
              ),

            // Active page content
            Expanded(child: pages[index]),
          ],
        ),
      ),
    );
  }
}

class _TopNavItem extends StatelessWidget {
  final String label;
  final bool active;
  final double height;
  final VoidCallback onTap;

  const _TopNavItem({
    required this.label,
    required this.active,
    required this.height,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.orange : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: active ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
