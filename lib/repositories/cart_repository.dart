import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item.dart';
import '../models/clothing.dart';

/// Accès au panier d'un utilisateur : sous-collection `users/{login}/cart`.
class CartRepository {
  CartRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _cart(String userId) =>
      _firestore.collection('users').doc(userId).collection('cart');

  /// Contenu du panier, mis à jour en temps réel.
  Stream<List<CartItem>> watch(String userId) {
    // Tri côté client : un `orderBy` exclurait les ajouts dont le
    // timestamp serveur n'est pas encore résolu.
    return _cart(userId).snapshots().map((snapshot) {
      final items = snapshot.docs.map(CartItem.fromSnapshot).toList();
      items.sort((a, b) => a.addedAt.compareTo(b.addedAt));
      return items;
    });
  }

  /// Ajoute un vêtement dans la taille choisie (par défaut sa taille unique).
  Future<void> add(String userId, Clothing clothing, {String? size}) =>
      _cart(userId).add(CartItem.fromClothing(clothing, size: size).toMap());

  Future<void> remove(String userId, String cartItemId) =>
      _cart(userId).doc(cartItemId).delete();
}
