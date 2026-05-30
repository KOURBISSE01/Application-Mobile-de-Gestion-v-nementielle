// ============================================================
// data/datasources/auth_service.dart
// Service d'authentification Firebase
// ============================================================

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/errors/failures.dart';

/// Résultat de l'authentification
class AuthResult {
  final User? user;
  final bool isAdmin;
  final String? userName; // Pour les utilisateurs non-admin

  const AuthResult({
    this.user,
    this.isAdmin = false,
    this.userName,
  });
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream de l'état d'authentification
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ──────────────────────────────────────────
  // CONNEXION ADMIN (email + password)
  // ──────────────────────────────────────────
  Future<User> signInAdmin({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseError(e.code));
    }
  }

  // ──────────────────────────────────────────
  // CONNEXION UTILISATEUR (nom uniquement = anonyme)
  // ──────────────────────────────────────────
  Future<User> signInAnonymousUser() async {
    try {
      // Si déjà connecté anonymement, on réutilise la session
      if (_auth.currentUser != null && _auth.currentUser!.isAnonymous) {
        return _auth.currentUser!;
      }
      final credential = await _auth.signInAnonymously();
      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseError(e.code));
    }
  }

  // ──────────────────────────────────────────
  // DÉCONNEXION
  // ──────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ──────────────────────────────────────────
  // VÉRIFIER SI ADMIN
  // L'admin est un utilisateur connecté par email (non anonyme)
  // ──────────────────────────────────────────
  bool get isAdmin {
    final user = _auth.currentUser;
    return user != null && !user.isAnonymous;
  }

  // ──────────────────────────────────────────
  // MAPPER LES ERREURS FIREBASE
  // ──────────────────────────────────────────
  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Aucun compte trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'invalid-email':
        return 'Adresse email invalide';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      case 'too-many-requests':
        return 'Trop de tentatives. Réessayez plus tard';
      case 'network-request-failed':
        return 'Erreur réseau. Vérifiez votre connexion';
      default:
        return 'Erreur d\'authentification : $code';
    }
  }
}

// Provider Riverpod
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
