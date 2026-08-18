import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  bool get isReady => Firebase.apps.isNotEmpty;

  User? get currentUser {
    if (!isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  bool get isLoggedIn => currentUser != null;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    _ensureReady();
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _ensureReady();
    final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();
  }

  Future<void> logout() async {
    if (!isReady) return;
    await FirebaseAuth.instance.signOut();
  }

  void _ensureReady() {
    if (!isReady) {
      throw StateError('Firebase is not configured');
    }
  }
}
