import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/birthdate_field.dart';
import '../widgets/image_source_picker.dart';
import '../widgets/user_avatar.dart';

/// Halaman Profil Pengguna (sesuai proposal 3.3.5):
/// - Foto profil CircleAvatar (image_picker)
/// - Nama, email, bio singkat, dan ringkasan jumlah anime favorit
/// - Tab Edit Profil ("Informasi Umum") & "Ubah Password"
class ProfileScreen extends StatefulWidget {
  final VoidCallback onProfileChanged;
  const ProfileScreen({super.key, required this.onProfileChanged});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _favoriteCount = 0;

  @override
  void initState() {
    super.initState();
    Session.dataVersion.addListener(_loadStats);
    _loadStats();
  }

  @override
  void dispose() {
    Session.dataVersion.removeListener(_loadStats);
    super.dispose();
  }

  Future<void> _loadStats() async {
    final userId = Session.currentUser?.id;
    if (userId == null) return;
    final favIds = await DatabaseHelper.instance.getFavoriteIds(userId);
    if (!mounted) return;
    setState(() => _favoriteCount = favIds.length);
  }

  Future<void> _changePhoto() async {
    final path = await ImageSourcePicker.show(context, folder: 'avatars');
    if (path == null) return;
    final user = Session.currentUser!.copyWith(avatar: path);
    await DatabaseHelper.instance.updateUser(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(Session.keyProfileImagePath, path);
    await Session.refreshUser();
    Session.notifyDataChanged();
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await Session.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  void _onSaved() {
    setState(() {});
    widget.onProfileChanged();
  }

  @override
  Widget build(BuildContext context) {
    final user = Session.currentUser!;
    final wide = MediaQuery.sizeOf(context).width > 820;

    final infoCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                UserAvatar(user: user, radius: 48),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: AppColors.orange,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.all(Radius.circular(2)),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.black,
                      ),
                      onPressed: _changePhoto,
                      tooltip: 'Ganti foto profil',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            Text(user.email, style: const TextStyle(color: AppColors.textMuted)),
            if (user.bio.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  user.bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFD0D0D6),
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            // Ringkasan jumlah anime favorit (sesuai proposal 3.3.5 d)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.favorite, size: 17, color: AppColors.orange),
                      SizedBox(width: 8),
                      Text(
                        'Anime Favorit',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$_favoriteCount Judul',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Chip(
              avatar: Icon(
                user.isAdmin ? Icons.shield : Icons.person,
                size: 16,
                color: user.isAdmin ? AppColors.orange : AppColors.textMuted,
              ),
              label: Text(user.roleLabel),
            ),
            const Divider(height: 24, color: AppColors.border),
            _infoRow(
              Icons.cake,
              'Tanggal Lahir',
              Validators.readableDate(user.birthdate),
            ),
            _infoRow(
              Icons.calendar_today,
              'Bergabung',
              Validators.readableDate(user.createdAt),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  side: const BorderSide(color: Color(0xFFEF4444)),
                ),
                icon: const Icon(Icons.logout, size: 17),
                label: const Text('Logout dari Akun'),
              ),
            ),
          ],
        ),
      ),
    );

    final tabs = Card(
      child: DefaultTabController(
        length: 2,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TabBar(
              indicatorColor: AppColors.orange,
              labelColor: AppColors.orange,
              unselectedLabelColor: AppColors.textMuted,
              dividerColor: AppColors.border,
              tabs: [
                Tab(icon: Icon(Icons.badge_outlined), text: 'Informasi Umum'),
                Tab(icon: Icon(Icons.lock_outline), text: 'Ubah Password'),
              ],
            ),
            SizedBox(
              height: 460,
              child: TabBarView(
                children: [
                  _GeneralInfoTab(onSaved: _onSaved),
                  const _ChangePasswordTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: wide ? 32 : 16,
          vertical: 20,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 4, height: 22, color: AppColors.orange),
                    const SizedBox(width: 10),
                    const Text(
                      'Profil Saya',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 340, child: infoCard),
                          const SizedBox(width: 16),
                          Expanded(child: tabs),
                        ],
                      )
                    : Column(
                        children: [infoCard, const SizedBox(height: 16), tabs],
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.orange),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tab "Informasi Umum": ubah nama, email, bio singkat, dan tanggal lahir.
class _GeneralInfoTab extends StatefulWidget {
  final VoidCallback onSaved;
  const _GeneralInfoTab({required this.onSaved});

  @override
  State<_GeneralInfoTab> createState() => _GeneralInfoTabState();
}

class _GeneralInfoTabState extends State<_GeneralInfoTab> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _bioController;
  DateTime? _birthdate;
  String? _birthdateError;

  @override
  void initState() {
    super.initState();
    final user = Session.currentUser!;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _bioController = TextEditingController(text: user.bio);
    _birthdate = DateTime.tryParse(user.birthdate);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _birthdateError = Validators.birthdate(_birthdate));
    if (!_formKey.currentState!.validate() || _birthdateError != null) return;

    final current = Session.currentUser!;
    final email = _emailController.text.trim();
    final other = await DatabaseHelper.instance.getUserByEmail(email);
    if (other != null && other.id != current.id) {
      _snack('Email sudah dipakai pengguna lain.');
      return;
    }

    await DatabaseHelper.instance.updateUser(
      current.copyWith(
        name: _nameController.text.trim(),
        email: email,
        bio: _bioController.text.trim(),
        birthdate: Validators.formatDate(_birthdate!),
      ),
    );
    await Session.refreshUser();
    Session.notifyDataChanged();
    _snack('Profil berhasil diperbarui');
    widget.onSaved();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _nameController,
            validator: Validators.name,
            decoration: const InputDecoration(
              labelText: 'Nama',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _emailController,
            validator: Validators.email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _bioController,
            maxLines: 2,
            maxLength: 160,
            decoration: const InputDecoration(
              labelText: 'Bio Singkat',
              hintText: 'Ceritakan genre atau anime favoritmu...',
              prefixIcon: Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 10),
          BirthdateField(
            value: _birthdate,
            errorText: _birthdateError,
            onChanged: (d) => setState(() {
              _birthdate = d;
              _birthdateError = Validators.birthdate(d);
            }),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save, size: 17),
            label: const Text('Simpan Perubahan'),
          ),
        ],
      ),
    );
  }
}

/// Tab "Ubah Password": password lama, password baru, konfirmasi.
class _ChangePasswordTab extends StatefulWidget {
  const _ChangePasswordTab();

  @override
  State<_ChangePasswordTab> createState() => _ChangePasswordTabState();
}

class _ChangePasswordTabState extends State<_ChangePasswordTab> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _currentError;
  bool _obscure = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _currentError = null);
    if (!_formKey.currentState!.validate()) return;

    final user = Session.currentUser!;
    if (DatabaseHelper.hashPassword(_currentController.text) != user.password) {
      setState(() => _currentError = 'Password saat ini salah');
      return;
    }

    await DatabaseHelper.instance.updateUser(
      user.copyWith(password: DatabaseHelper.hashPassword(_newController.text)),
    );
    await Session.refreshUser();
    _currentController.clear();
    _newController.clear();
    _confirmController.clear();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password berhasil diperbarui')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _currentController,
            obscureText: _obscure,
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Password saat ini wajib diisi' : null,
            decoration: InputDecoration(
              labelText: 'Password Saat Ini',
              prefixIcon: const Icon(Icons.lock_outline),
              errorText: _currentError,
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _newController,
            obscureText: _obscure,
            validator: Validators.password,
            decoration: const InputDecoration(
              labelText: 'Password Baru',
              prefixIcon: Icon(Icons.lock_reset),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmController,
            obscureText: _obscure,
            validator: (v) =>
                v != _newController.text ? 'Konfirmasi password tidak cocok' : null,
            decoration: const InputDecoration(
              labelText: 'Konfirmasi Password Baru',
              prefixIcon: Icon(Icons.check_circle_outline),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.key, size: 17),
            label: const Text('Ubah Password'),
          ),
        ],
      ),
    );
  }
}
