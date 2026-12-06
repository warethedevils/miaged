import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Identité renvoyée par un fournisseur de connexion (Google, Apple).
class SocialIdentity {
  const SocialIdentity({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.provider,
  });

  final String uid;
  final String email;
  final String displayName;
  final String provider;
}

/// Erreur compréhensible par l'utilisateur.
class SocialAuthException implements Exception {
  const SocialAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Connexion via un compte Google ou Apple.
abstract interface class SocialAuthService {
  /// Retourne `null` si l'utilisateur a fermé la fenêtre de connexion.
  Future<SocialIdentity?> signInWithGoogle();
  Future<SocialIdentity?> signInWithApple();
  Future<void> signOut();
}

/// Implémentation Firebase Authentication.
///
/// Les fournisseurs doivent être activés dans la console Firebase
/// (Authentication → Sign-in method). Apple nécessite en plus un compte
/// Apple Developer.
class FirebaseSocialAuthService implements SocialAuthService {
  FirebaseSocialAuthService({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  @override
  Future<SocialIdentity?> signInWithGoogle() => _signIn(
    GoogleAuthProvider()
      ..addScope('email')
      ..setCustomParameters({'prompt': 'select_account'}),
    'google',
  );

  @override
  Future<SocialIdentity?> signInWithApple() => _signIn(
    AppleAuthProvider()
      ..addScope('email')
      ..addScope('name'),
    'apple',
  );

  @override
  Future<void> signOut() => _auth.signOut();

  Future<SocialIdentity?> _signIn(AuthProvider provider, String name) async {
    try {
      final credential = kIsWeb
          ? await _auth.signInWithPopup(provider)
          : await _auth.signInWithProvider(provider);
      final user = credential.user;
      if (user == null) return null;
      return SocialIdentity(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
        provider: name,
      );
    } on FirebaseAuthException catch (error) {
      developer.log(
        'Connexion $name échouée',
        name: 'MIAGED.auth',
        error: error,
      );
      switch (error.code) {
        case 'popup-closed-by-user':
        case 'cancelled-popup-request':
        case 'web-context-canceled':
        case 'canceled':
          return null;
        case 'operation-not-allowed':
        case 'invalid-oauth-client-id':
        case 'configuration-not-found':
          throw SocialAuthException(
            'La connexion ${_label(name)} n\'est pas encore activée '
            'dans la console Firebase.',
          );
        case 'account-exists-with-different-credential':
          throw const SocialAuthException(
            'Un compte existe déjà avec cette adresse e-mail.',
          );
        default:
          throw SocialAuthException(
            'Connexion ${_label(name)} impossible (${error.code}).',
          );
      }
    } catch (error) {
      developer.log(
        'Connexion $name échouée',
        name: 'MIAGED.auth',
        error: error,
      );
      throw SocialAuthException('Connexion ${_label(name)} impossible.');
    }
  }

  static String _label(String provider) =>
      provider == 'apple' ? 'Apple' : 'Google';
}
