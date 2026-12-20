import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database_helper.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import '../utils/validators.dart';
import '../widgets/birthdate_field.dart';
import '../widgets/glass_card.dart';
import '../widgets/sakura_background.dart';

/// Halaman Registrasi dengan validasi real-time:
/// indikator kekuatan password, kecocokan password, minimal usia,
/// dan persetujuan syarat & ketentuan.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  DateTime? _birthdate;
  String? _birthdateError;
  String _errorText = '';
  bool _agreeTerms = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  int get _strength => Validators.passwordStrength(_passwordController.text);

  bool get _passwordsMatch =>
      _confirmController.text.isNotEmpty &&
      _confirmController.text == _passwordController.text;

  Future<void> _signUp() async {
    setState(() {
      _errorText = '';
      _birthdateError = Validators.birthdate(_birthdate);
    });
    final formValid = _formKey.currentState!.validate();
    if (!formValid || _birthdateError != null) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _isLoading = true);
    final existing = await DatabaseHelper.instance.getUserByEmail(email);
    if (existing != null) {
      setState(() {
        _isLoading = false;
        _errorText = 'Email sudah terdaftar, silakan login.';
      });
      return;
    }

    await DatabaseHelper.instance.insertUser(
      User(
        name: name,
        email: email,
        password: DatabaseHelper.hashPassword(password),
        birthdate: Validators.formatDate(_birthdate!),
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Registrasi berhasil! Silakan login.')),
    );
    Navigator.pushReplacementNamed(context, '/signin');
  }

  void _showTerms() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Syarat & Ketentuan'),
        content: const SingleChildScrollView(
          child: Text(
            '1. AniVerse adalah portal informasi anime, bukan layanan streaming.\n'
            '2. Pengguna wajib berusia minimal 13 tahun.\n'
            '3. Data akun disimpan secara lokal di perangkat.\n'
            '4. Dilarang menyalahgunakan aplikasi untuk hal yang merugikan pihak lain.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strengthColors = [
      Colors.redAccent,
      Colors.orangeAccent,
      Colors.amber,
      Colors.lightGreen,
      Colors.greenAccent,
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: SakuraBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: GlassCard(
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Buat Akun Baru',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Gabung dengan komunitas wibu sekarang!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        validator: Validators.name,
                        decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      BirthdateField(
                        value: _birthdate,
                        errorText: _birthdateError,
                        onChanged: (d) => setState(() {
                          _birthdate = d;
                          _birthdateError = Validators.birthdate(d);
                        }),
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
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        validator: Validators.password,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                      ),
                      if (_passwordController.text.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_strength + 1) / 5,
                            minHeight: 6,
                            color: strengthColors[_strength],
                            backgroundColor: AppColors.surfaceLight,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kekuatan password: ${Validators.strengthLabel(_strength)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: strengthColors[_strength],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscurePassword,
                        onChanged: (_) => setState(() {}),
                        validator: (v) => v != _passwordController.text
                            ? 'Password tidak cocok'
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Konfirmasi Password',
                          prefixIcon: const Icon(Icons.lock_reset),
                          suffixIcon: _confirmController.text.isEmpty
                              ? null
                              : Icon(
                                  _passwordsMatch
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: _passwordsMatch
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Checkbox(
                            value: _agreeTerms,
                            onChanged: (v) =>
                                setState(() => _agreeTerms = v ?? false),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                text: 'Saya menyetujui ',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'syarat dan ketentuan',
                                    style: const TextStyle(
                                      color: AppColors.pink,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = _showTerms,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_errorText.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            _errorText,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        // tombol aktif hanya jika syarat & ketentuan disetujui
                        onPressed: _agreeTerms && !_isLoading ? _signUp : null,
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Daftar Sekarang'),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            text: 'Sudah punya akun? ',
                            style: const TextStyle(color: AppColors.textMuted),
                            children: [
                              TextSpan(
                                text: 'Masuk',
                                style: const TextStyle(
                                  color: AppColors.pink,
                                  fontWeight: FontWeight.bold,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => Navigator.pushReplacementNamed(
                                    context,
                                    '/signin',
                                  ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
