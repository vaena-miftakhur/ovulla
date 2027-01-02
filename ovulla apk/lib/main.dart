import 'package:flutter/material.dart';
import 'package:ovulla/features/auth/presentation/screens/auth_routes.dart';
import 'package:ovulla/features/main_shell/presentation/screens/main_shell_screen.dart';
import 'package:ovulla/features/onboarding/presentation/screens/mode_selection_screen.dart';
import 'package:ovulla/features/onboarding/presentation/screens/questionnaire_screen.dart';
import 'package:ovulla/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:ovulla/features/onboarding/presentation/screens/welcome_screen.dart';


void main() {
  runApp(const Ovulla());
}

class Ovulla extends StatelessWidget {
  const Ovulla({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateRoute: authRoute,
      routes: {
        "/": (context) => SplashScreen(),
        "welcome": (context) => const WelcomeScreen(),
        "mode-selection": (context) => ModeSelectionScreen(),
        "/questionnaire": (context) => QuestionnaireScreen(),
        '/home-siklus': (context) => MainShellScreen(),
        '/home-promil': (context) => MainShellScreen(),
        '/home-cegah': (context) => MainShellScreen(),
      },
      initialRoute: "/",
    );
  }
}