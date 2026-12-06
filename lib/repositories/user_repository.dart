import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

/// Accès à la collection `users` : authentification et profil.
class UserRepository {
  UserRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  /// Vérifie le couple login / mot de passe en base.
  ///
  /// Retourne l'utilisateur s'il existe, `null` sinon (un log est alors écrit
  /// dans la console, conformément au critère d'acceptance #5 de l'US#1).
  Future<AppUser?> authenticate(String login, String password) async {
    final trimmedLogin = login.trim();
    if (trimmedLogin.isEmpty || password.isEmpty) {
      _log('Connexion refusée : login ou mot de passe vide.');
      return null;
    }

    final user = await _findByLogin(trimmedLogin);
    if (user == null) {
      _log('Connexion refusée : l\'utilisateur "$trimmedLogin" n\'existe pas.');
      return null;
    }
    if (user.password != password) {
      _log('Connexion refusée : mot de passe incorrect pour "$trimmedLogin".');
      return null;
    }

    _log('Connexion réussie : "$trimmedLogin".');
    return user;
  }

  /// Crée un nouveau compte (inscription).
  ///
  /// Lève [LoginAlreadyUsedException] si le login est déjà pris.
  Future<AppUser> register(AppUser user) async {
    final login = user.login.trim();
    final doc = _users.doc(login);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(doc);
      if (existing.exists) throw LoginAlreadyUsedException(login);
      transaction.set(doc, user.toMap());
    });
    _log('Inscription réussie : "$login".');
    return AppUser.fromMap(login, user.toMap());
  }

  /// Crée ou met à jour le profil d'un utilisateur connecté via Google
  /// ou Apple (le document est identifié par l'uid Firebase Auth).
  Future<AppUser> upsertSocialUser({
    required String uid,
    required String email,
    required String displayName,
    required String provider,
  }) async {
    final doc = _users.doc(uid);
    final existing = await doc.get();
    if (existing.exists) return AppUser.fromSnapshot(existing);

    final user = AppUser(
      id: uid,
      login: email.isNotEmpty ? email : uid,
      password: '',
      displayName: displayName,
      provider: provider,
    );
    await doc.set(user.toMap());
    _log('Compte $provider créé pour "${user.login}".');
    return user;
  }

  /// Relit le profil depuis la base (données toujours à jour).
  Future<AppUser?> fetch(String id) async {
    final doc = await _users.doc(id).get();
    return doc.exists ? AppUser.fromSnapshot(doc) : null;
  }

  /// Enregistre les informations modifiables du profil.
  Future<void> update(AppUser user) =>
      _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));

  /// Cherche d'abord le document dont l'id est le login (modèle de l'énoncé),
  /// puis un document ayant un champ `login` correspondant.
  Future<AppUser?> _findByLogin(String login) async {
    final byId = await _users.doc(login).get();
    if (byId.exists) return AppUser.fromSnapshot(byId);

    final byField = await _users
        .where('login', isEqualTo: login)
        .limit(1)
        .get();
    if (byField.docs.isEmpty) return null;
    return AppUser.fromSnapshot(byField.docs.first);
  }

  void _log(String message) => developer.log(message, name: 'MIAGED.auth');
}

/// Le login choisi à l'inscription appartient déjà à un autre compte.
class LoginAlreadyUsedException implements Exception {
  const LoginAlreadyUsedException(this.login);

  final String login;

  @override
  String toString() => 'Le login "$login" est déjà utilisé.';
}
