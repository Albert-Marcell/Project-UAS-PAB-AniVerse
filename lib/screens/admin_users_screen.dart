import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../data/session.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/birthdate_field.dart';
import '../widgets/user_avatar.dart';

/// Halaman Kelola User & Hak Akses (khusus admin):
/// cari pengguna, tambah user baru, dan jadikan/cabut admin.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchController = TextEditingController();
  List<User> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Session.dataVersion.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    Session.dataVersion.removeListener(_load);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final users = await DatabaseHelper.instance.getUsers(
      keyword: _searchController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _users = users;
      _loading = false;
    });
  }

  Future<void> _toggleAdmin(User user) async {
    final makeAdmin = !user.isAdmin;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(makeAdmin ? 'Jadikan Admin' : 'Cabut Admin'),
        content: Text(
          makeAdmin
              ? 'Berikan hak akses admin kepada ${user.name}?'
              : 'Cabut hak akses admin dari ${user.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseHelper.instance.updateUser(user.copyWith(isAdmin: makeAdmin));
    Session.notifyDataChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          makeAdmin
              ? '${user.name} sekarang admin'
              : 'Hak admin ${user.name} dicabut',
        ),
      ),
    );
  }

  Future<void> _openAddUser() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (context) => const _AddUserSheet(),
    );
    if (added == true) {
      Session.notifyDataChanged();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User baru berhasil ditambahkan')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = Session.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola User & Hak Akses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddUser,
        backgroundColor: AppColors.pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Tambah User'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _load(),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau email...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                ? const Center(
                    child: Text(
                      'Pengguna tidak ditemukan.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                    itemCount: _users.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      final isMe = user.id == me.id;
                      return Card(
                        margin: EdgeInsets.zero,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          leading: UserAvatar(user: user),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${index + 1}. ${user.name}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              _roleBadge(user.isAdmin),
                            ],
                          ),
                          subtitle: Text(
                            '${user.email}\nLahir: ${Validators.readableDate(user.birthdate)}',
                            style: const TextStyle(color: AppColors.textMuted),
                          ),
                          isThreeLine: true,
                          trailing: isMe
                              ? const Text(
                                  'Anda',
                                  style: TextStyle(color: AppColors.textMuted),
                                )
                              : TextButton(
                                  onPressed: () => _toggleAdmin(user),
                                  style: TextButton.styleFrom(
                                    foregroundColor: user.isAdmin
                                        ? Colors.redAccent
                                        : AppColors.gold,
                                  ),
                                  child: Text(
                                    user.isAdmin ? 'Cabut Admin' : 'Jadikan Admin',
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _roleBadge(bool isAdmin) {
    final color = isAdmin ? AppColors.gold : AppColors.pinkSoft;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        isAdmin ? 'admin' : 'user',
        style: TextStyle(color: color, fontSize: 11),
      ),
    );
  }
}

/// Form "Tambah User Baru" (nama, email, tanggal lahir, password, admin?).
class _AddUserSheet extends StatefulWidget {
  const _AddUserSheet();

  @override
  State<_AddUserSheet> createState() => _AddUserSheetState();
}

class _AddUserSheetState extends State<_AddUserSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  DateTime? _birthdate;
  String? _birthdateError;
  String? _emailError;
  bool _isAdmin = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _emailError = null;
      _birthdateError = Validators.birthdate(_birthdate);
    });
    if (!_formKey.currentState!.validate() || _birthdateError != null) return;

    final email = _emailController.text.trim();
    if (await DatabaseHelper.instance.getUserByEmail(email) != null) {
      setState(() => _emailError = 'Email sudah terdaftar');
      return;
    }
    await DatabaseHelper.instance.insertUser(
      User(
        name: _nameController.text.trim(),
        email: email,
        password: DatabaseHelper.hashPassword(_passwordController.text),
        birthdate: Validators.formatDate(_birthdate!),
        isAdmin: _isAdmin,
      ),
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Tambah User Baru',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                validator: Validators.name,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                validator: Validators.email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _emailError,
                ),
              ),
              const SizedBox(height: 12),
              BirthdateField(
                value: _birthdate,
                errorText: _birthdateError,
                onChanged: (d) => setState(() {
                  _birthdate = d;
                  _birthdateError = Validators.birthdate(d);
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                validator: Validators.password,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              CheckboxListTile(
                value: _isAdmin,
                onChanged: (v) => setState(() => _isAdmin = v ?? false),
                title: const Text('Jadikan sebagai admin'),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('Simpan User'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
