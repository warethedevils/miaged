import 'package:cloud_firestore/cloud_firestore.dart';

import 'clothing.dart';

/// Ligne du panier, stockée dans `users/{login}/cart/{id}`.
///
/// Les informations du vêtement sont recopiées au moment de l'ajout
/// (comme sur un vrai site marchand : le prix du panier est figé).
class CartItem {
  CartItem({
    required this.id,
    required this.clothingId,
    required this.title,
    required this.size,
    required this.price,
    required this.image,
    this.brand = '',
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  final String id;
  final String clothingId;
  final String title;

  /// Taille choisie par l'utilisateur.
  final String size;
  final double price;
  final String image;
  final String brand;
  final DateTime addedAt;

  factory CartItem.fromClothing(Clothing clothing, {String? size}) => CartItem(
    id: '',
    clothingId: clothing.id,
    title: clothing.title,
    size: size ?? clothing.size,
    price: clothing.price,
    image: clothing.image,
    brand: clothing.brand,
  );

  factory CartItem.fromMap(String id, Map<String, dynamic> data) {
    final addedAt = data['addedAt'];
    return CartItem(
      id: id,
      clothingId: (data['clothingId'] as String?) ?? '',
      title: (data['title'] as String?) ?? 'Sans titre',
      size: (data['size'] as String?) ?? '-',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      image: (data['image'] as String?) ?? '',
      brand: (data['brand'] as String?) ?? '',
      // Un timestamp serveur en attente est lu comme null : l'article
      // vient d'être ajouté, on le place donc en fin de liste.
      addedAt: addedAt is Timestamp ? addedAt.toDate() : DateTime.now(),
    );
  }

  factory CartItem.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) =>
      CartItem.fromMap(doc.id, doc.data() ?? const {});

  Map<String, dynamic> toMap() => {
    'clothingId': clothingId,
    'title': title,
    'size': size,
    'price': price,
    'image': image,
    'brand': brand,
    'addedAt': FieldValue.serverTimestamp(),
  };
}

/// Somme des prix d'une liste d'articles du panier.
double cartTotal(Iterable<CartItem> items) =>
    items.fold(0, (total, item) => total + item.price);
