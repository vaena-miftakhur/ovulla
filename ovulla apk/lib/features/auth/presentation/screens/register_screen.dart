import 'package:flutter/material.dart';
import 'package:ovulla/core/services/google_auth_service.dart';
import 'package:ovulla/features/auth/data/auth_repository.dart';
import 'package:ovulla/features/onboarding/presentation/screens/welcome_screen.dart';
import 'auth_shell.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _authRepository = AuthRepository();
  bool _isLoading = false;

  String? nameError;
  String? emailError;
  String? passwordError;

  @override
  void initState() {
    super.initState();
    nameController.addListener(() {
      if (nameError != null) {
        setState(() => nameError = null);
      }
    });
    emailController.addListener(() {
      if (emailError != null) {
        setState(() => emailError = null);
      }
    });
    passwordController.addListener(() {
      if (passwordError != null) {
        setState(() => passwordError = null);
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? _validateName(String value) {
    if (value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    return null;
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!trimmed.contains('@')) {
      return 'Email harus mengandung karakter @.';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  String? _validatePassword(String value) {
    if (value.isEmpty) {
      return 'Kata sandi wajib diisi.';
    }
    if (value.length < 8) {
      return 'Kata sandi minimal 8 karakter.';
    }
    return null;
  }

  Widget _buildFieldError(String? message) {
    if (message == null) return const SizedBox(height: 8);
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8, left: 4),
      child: Text(
        message,
        style: appFont(12, FontWeight.w600, Colors.redAccent),
      ),
    );
  }

  Future<void> _finish() async {
    if (_isLoading) return;

    final nextNameError = _validateName(nameController.text);
    final nextEmailError = _validateEmail(emailController.text);
    final nextPasswordError = _validatePassword(passwordController.text);

    setState(() {
      nameError = nextNameError;
      emailError = nextEmailError;
      passwordError = nextPasswordError;
    });

    if (nextNameError != null ||
        nextEmailError != null ||
        nextPasswordError != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authRepository.register(
        name: nameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun berhasil dibuat. Silakan masuk.')),
      );
      Navigator.pushReplacementNamed(context, 'login');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        passwordError = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

    Future<void> _daftarGoogle() async {
    try {
      final idToken = await GoogleAuthService.getIdToken();
      await _authRepository.loginGoogle(idToken);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, 'mode-selection');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal daftar dengan Google: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Buat akunmu',
      subtitle: 'Pantau siklus dan masa suburmu dengan mudah.',
      onClose: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      },
      children: [
        AuthField(
          label: 'Nama Lengkap',
          hint: 'Masukkan nama lengkap',
          icon: Icons.person_outline_rounded,
          controller: nameController,
          capitalization: TextCapitalization.words,
        ),
        _buildFieldError(nameError),
        AuthField(
          label: 'Email',
          hint: 'Masukkan alamat email',
          icon: Icons.mail_outline_rounded,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
        ),
        _buildFieldError(emailError),
        AuthField(
          label: 'Password',
          hint: 'Masukkan kata sandi (min. 8 karakter)',
          icon: Icons.lock_outline_rounded,
          controller: passwordController,
          isPassword: true,
        ),
        _buildFieldError(passwordError),
        const SizedBox(height: 6),
        PrimaryButton(
          label: _isLoading ? 'Memproses...' : 'Daftar',
          onPressed: _isLoading ? () {} : () => _finish(),
        ),
        GoogleSection(
          label: 'Daftar dengan Google',
          onPressed: _daftarGoogle,
        ),
        const SizedBox(height: 10),
        FooterLink(
          question: 'Sudah punya akun? ',
          action: 'Masuk',
          onTap: () => Navigator.pushReplacementNamed(context, 'login'),
        ),
      ],
    );
  }
}