import 'package:flutter/material.dart';
import 'package:ovulla/core/services/google_auth_service.dart';
import 'package:ovulla/features/auth/data/auth_repository.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';
import 'package:ovulla/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/features/auth/data/questionnaire_repository.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';
import 'auth_shell.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _authRepository = AuthRepository();
  final _modeRepository = ModeRepository();

  bool rememberMe = false;
  bool _isLoading = false;
  String? emailError;
  String? passwordError;

  @override
  void initState() {
    super.initState();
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
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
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
    if (value.length < 6) {
      return 'Kata sandi minimal 6 karakter.';
    }
    return null;
  }

    Future<void> _bukaBeranda() async {
    int? modeId;
    try {
      final profile = await _modeRepository.fetchMyProfile();
      final data = profile['data'] ?? profile;
      final user = data['user'] ?? data;
      modeId = int.tryParse('${user['mode']?['id'] ?? user['mode_id']}');
    } catch (_) {
      modeId = null;
    }

    if (!mounted) return;

    if (modeId == null) {
      Navigator.pushReplacementNamed(context, 'mode-selection');
      return;
    }

    final mode = modeId == 1 ? AppMode.promil : AppMode.menstruasi;

    try {
      final data = await QuestionnaireRepository().load(mode);
      if (data != null) CycleDataStore.data.value = data;
    } catch (e) {
      debugPrint('Gagal memuat kuesioner: $e');
    }

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      modeId == 1 ? '/home-promil' : '/home-siklus',
      (route) => false,
      arguments: CycleDataStore.data.value,
    );
  }

  Future<void> _submitLogin() async {
    if (_isLoading) return;

    final nextEmailError = _validateEmail(emailController.text);
    final nextPasswordError = _validatePassword(passwordController.text);

    setState(() {
      emailError = nextEmailError;
      passwordError = nextPasswordError;
    });

    if (nextEmailError != null || nextPasswordError != null) return;

    setState(() => _isLoading = true);
    try {
      await _authRepository.login(
        email: emailController.text,
        password: passwordController.text,
        rememberMe: rememberMe,
      );
      await _bukaBeranda();
    } catch (e) {
      if (!mounted) return;
      setState(() =>
          passwordError = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _masukGoogle() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);
    try {
      final idToken = await GoogleAuthService.getIdToken();
      await _authRepository.loginGoogle(idToken);
      await _bukaBeranda();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal masuk dengan Google: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Selamat datang',
      subtitle: 'Masuk untuk lanjut mengetahui siklusmu.',
      onClose: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      },
      children: [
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
          hint: 'Masukkan kata sandi',
          icon: Icons.lock_outline_rounded,
          controller: passwordController,
          isPassword: true,
        ),
        _buildFieldError(passwordError),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: rememberMe,
                  activeColor: AppColors.blue,
                  onChanged: (v) => setState(() => rememberMe = v ?? false),
                ),
                Text('Remember Me', style: appFont(13, FontWeight.w700)),
              ],
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, 'forgot-password'),
              child: Text(
                'Forgot Password',
                style: appFont(13, FontWeight.w700, AppColors.blue),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: _isLoading ? 'Memproses...' : 'Login',
          onPressed: _isLoading ? () {} : () => _submitLogin(),
        ),
        GoogleSection(
          label: 'Masuk dengan Google',
          onPressed: _masukGoogle,
        ),
        const SizedBox(height: 10),
        FooterLink(
          question: 'Belum punya akun? ',
          action: 'Daftar',
          onTap: () => Navigator.pushReplacementNamed(context, 'register'),
        ),
      ],
    );
  }
}
