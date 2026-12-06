import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/order.dart';

/// Commandes d'un utilisateur : sous-collection `users/{login}/orders`.
class OrderRepository {
  OrderRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _user(String userId) =>
      _firestore.collection('users').doc(userId);

  /// Enregistre la commande et vide le panier en une seule écriture
  /// atomique (tout réussit ou rien n'est modifié).
  Future<ShopOrder> place(String userId, ShopOrder order) async {
    final orderDoc = _user(userId).collection('orders').doc();
    final cart = await _user(userId).collection('cart').get();

    final batch = _firestore.batch()..set(orderDoc, order.toMap());
    for (final item in cart.docs) {
      batch.delete(item.reference);
    }
    await batch.commit();

    return ShopOrder.fromMap(orderDoc.id, order.toMap());
  }

  /// Historique des commandes, de la plus récente à la plus ancienne.
  Stream<List<ShopOrder>> watch(String userId) {
    return _user(userId).collection('orders').snapshots().map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => ShopOrder.fromMap(doc.id, doc.data()))
          .toList();
      orders.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
      return orders;
    });
  }
}
