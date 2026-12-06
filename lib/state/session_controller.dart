import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';

/// Utilisateur actuellement connecté, partagé dans toute l'application.
class SessionController extends ChangeNotifier {
  SessionController(this._users);

  final UserRepository _users;
  AppUser? _user;

  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  /// Retourne `true` si la connexion a réussi.
  Future<bool> login(String login, String password) async {
    final user = await _users.authenticate(login, password);
    if (user == null) return false;
    _user = user;
    notifyListeners();
    return true;
  }

  /// Relit le profil depuis la base de données.
  Future<AppUser?> refreshProfile() async {
    final current = _user;
    if (current == null) return null;
    final fresh = await _users.fetch(current.id);
    if (fresh != null) {
      _user = fresh;
      notifyListeners();
    }
    return _user;
  }

  Future<void> updateProfile(AppUser updated) async {
    await _users.update(updated);
    _user = updated;
    notifyListeners();
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}
