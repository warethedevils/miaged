import 'package:flutter/foundation.dart';

/// Onglet sélectionné dans la barre de navigation du bas.
///
/// Fourni au niveau de l'application pour qu'un écran ouvert par-dessus
/// (fiche produit, confirmation de commande…) puisse changer d'onglet.
class HomeNavigation extends ValueNotifier<int> {
  HomeNavigation() : super(buyTab);

  static const int buyTab = 0;
  static const int cartTab = 1;
  static const int profileTab = 2;
}
