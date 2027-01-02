import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ovulla/core/enums/app_mode.dart';
import 'package:ovulla/core/services/auth_storage.dart';
import 'package:ovulla/features/auth/data/mode_repository.dart';
import 'package:ovulla/features/auth/data/questionnaire_repository.dart';
import 'package:ovulla/features/shared_features/calendar/models/menstrual_cycle_record.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleXAnimation;

  @override
  void initState() {
    super.initState();

    // Durasi animasi splash screen (1.5 detik)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Animasi teks bergerak dari bawah ke tengah/posisi pas
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.5), // Mulai dari bawah
      end: Offset.zero, // Berhenti di posisi normal tengah
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    // Animasi kemunculan (Fade In)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // Animasi samping-sampingnya "membuka" (Skala horizontal dari 0.2 ke 1.0 agar terasa melebar dari tengah)
    _scaleXAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );

    // Jalankan animasi
    _controller.forward();

    // Timer setelah 3 detik, otomatis pindah ke Welcome Screen
    Timer(const Duration(seconds: 3), _cekLogin);
  }

  Future<void> _cekLogin() async {
    var route = 'welcome';
    try {
      if (await AuthStorage().getAccessToken() != null) {
        final res = await ModeRepository().fetchMyProfile();
        final data = res['data'] ?? res;
        final user = data['user'] ?? data;
        final modeId = int.tryParse('${user['mode']?['id'] ?? user['mode_id']}');

        if (modeId == null) {
          route = 'mode-selection';
        } else {
          final mode = modeId == 1 ? AppMode.promil : AppMode.menstruasi;
          final cycle = await QuestionnaireRepository().load(mode);
          if (cycle != null) CycleDataStore.data.value = cycle;
          route = modeId == 1 ? '/home-promil' : '/home-siklus';
        }
      }
    } catch (e) {
      debugPrint('Auto login gagal: $e'); // token kedaluwarsa / server mati
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF042553), // Background gelap senada
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: ScaleTransition(
              scale: _scaleXAnimation,
              child: const Text(
                "Ovulla",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 52, // Ukuran teks dibuat lebih besar agar estetik sebagai pusat perhatian
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4.0, // Spasi huruf renggang agar terlihat elegan
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}