import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../services/social_auth_service.dart';

/// Utilisateur actuellement connecté, partagé dans toute l'application.
class SessionController extends ChangeNotifier {
  SessionController(this._users, this._socialAuth);

  final UserRepository _users;
  final SocialAuthService _socialAuth;
  AppUser? _user;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  /// Connexion login / mot de passe. Retourne `true` en cas de succès.
  Future<bool> login(String login, String password) async {
    final user = await _users.authenticate(login, password);
    if (user == null) return false;
    _setUser(user);
    return true;
  }

  /// Inscription puis connexion automatique.
  Future<void> register(AppUser user) async {
    _setUser(await _users.register(user));
  }

  /// Retourne `false` si l'utilisateur a annulé.
  Future<bool> loginWithGoogle() => _loginWith(_socialAuth.signInWithGoogle);

  Future<bool> loginWithApple() => _loginWith(_socialAuth.signInWithApple);

  Future<bool> _loginWith(Future<SocialIdentity?> Function() signIn) async {
    final identity = await signIn();
    if (identity == null) return false;
    _setUser(
      await _users.upsertSocialUser(
        uid: identity.uid,
        email: identity.email,
        displayName: identity.displayName,
        provider: identity.provider,
      ),
    );
    return true;
  }

  /// Relit le profil depuis la base de données.
  Future<AppUser?> refreshProfile() async {
    final current = _user;
    if (current == null) return null;
    final fresh = await _users.fetch(current.id);
    if (fresh != null) _setUser(fresh);
    return _user;
  }

  Future<void> updateProfile(AppUser updated) async {
    await _users.update(updated);
    _setUser(updated);
  }

  void logout() {
    if (_user?.provider != AuthProviders.password) {
      _socialAuth.signOut().catchError((Object _) {});
    }
    _user = null;
    notifyListeners();
  }

  void _setUser(AppUser user) {
    _user = user;
    notifyListeners();
  }
}
