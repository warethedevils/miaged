import 'package:cloud_firestore/cloud_firestore.dart';

/// Catégories de vêtements reconnues par l'application (et par l'IA).
abstract final class ClothingCategories {
  static const List<String> all = [
    'Haut',
    'Chemise',
    'Pull',
    'Veste',
    'Manteau',
    'Pantalon',
    'Short',
    'Jupe',
    'Robe',
    'Chaussures',
    'Accessoire',
  ];

  /// Valeur utilisée quand aucune catégorie connue ne correspond.
  static const String fallback = 'Accessoire';
}

/// Vêtement proposé à la vente, stocké dans la collection Firestore `clothes`.
class Clothing {
  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.image,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;

  /// URL http(s) ou data URI (`data:image/jpeg;base64,...`) de l'image.
  final String image;

  /// Login de l'utilisateur qui a ajouté le vêtement (null pour les données initiales).
  final String? createdBy;
  final DateTime? createdAt;

  factory Clothing.fromMap(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return Clothing(
      id: id,
      title: (data['title'] as String?) ?? 'Sans titre',
      category: (data['category'] as String?) ?? ClothingCategories.fallback,
      size: (data['size'] as String?) ?? '-',
      brand: (data['brand'] as String?) ?? '-',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      image: (data['image'] as String?) ?? '',
      createdBy: data['createdBy'] as String?,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
    );
  }

  factory Clothing.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Clothing.fromMap(doc.id, doc.data() ?? const {});

  Map<String, dynamic> toMap() => {
    'title': title,
    'category': category,
    'size': size,
    'brand': brand,
    'price': price,
    'image': image,
    if (createdBy != null) 'createdBy': createdBy,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}
