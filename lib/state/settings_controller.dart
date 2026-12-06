import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Préférences de l'application, conservées sur l'appareil.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
    : _checkoutEnabled = _prefs?.getBool(_checkoutKey) ?? false;

  static const String _checkoutKey = 'checkoutEnabled';

  /// `null` dans les tests : les préférences restent alors en mémoire.
  final SharedPreferences? _prefs;
  bool _checkoutEnabled;

  /// Active le bouton « Commander » du panier (livraison + paiement).
  ///
  /// Désactivé par défaut : l'US#4 de l'énoncé demande qu'aucun autre bouton
  /// d'action ne soit présent sur le panier dans la version MVP.
  bool get checkoutEnabled => _checkoutEnabled;

  set checkoutEnabled(bool value) {
    if (value == _checkoutEnabled) return;
    _checkoutEnabled = value;
    _prefs?.setBool(_checkoutKey, value);
    notifyListeners();
  }
}
