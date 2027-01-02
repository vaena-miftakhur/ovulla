import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  static bool _siap = false;

  static Future<String> getIdToken() async {
    if (!_siap) {
      await GoogleSignIn.instance.initialize(
        serverClientId: '959698695038-5f48i9enoipetlk9a9q9uvbesq7k8qsg.apps.googleusercontent.com',
      );
      _siap = true;
    }
    final akun = await GoogleSignIn.instance.authenticate();
    return akun.authentication.idToken!;
  }
}