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

/// Rayons de la boutique.
abstract final class Genders {
  static const String women = 'Femme';
  static const String men = 'Homme';
  static const List<String> all = [women, men];
}

/// Tailles proposées par défaut quand un vêtement n'en précise pas.
const List<String> defaultSizes = ['XS', 'S', 'M', 'L', 'XL'];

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
    this.gender = Genders.women,
    this.sizes = const [],
    this.oldPrice,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String title;
  final String category;

  /// Taille du vêtement (champ demandé par l'énoncé). Quand plusieurs
  /// tailles sont disponibles, voir [availableSizes].
  final String size;
  final String brand;
  final double price;

  /// URL http(s) ou data URI (`data:image/jpeg;base64,...`) de l'image.
  final String image;

  /// Rayon : [Genders.women] ou [Genders.men].
  final String gender;

  /// Tailles disponibles à la vente (vide = seulement [size]).
  final List<String> sizes;

  /// Prix avant réduction : renseigné uniquement pour les articles soldés.
  final double? oldPrice;

  /// Login de l'utilisateur qui a ajouté le vêtement (null pour les données initiales).
  final String? createdBy;
  final DateTime? createdAt;

  bool get isOnSale => oldPrice != null && oldPrice! > price;

  /// Pourcentage de réduction arrondi (ex : 30 pour -30 %).
  int get discountPercent =>
      isOnSale ? ((1 - price / oldPrice!) * 100).round() : 0;

  List<String> get availableSizes => sizes.isNotEmpty ? sizes : [size];

  /// Images de la galerie de la fiche produit. Pour les photos Unsplash,
  /// on ajoute deux plans rapprochés générés par recadrage.
  List<String> get gallery {
    if (!image.startsWith('https://images.unsplash.com/')) return [image];
    final base = image.split('?').first;
    return [
      image,
      '$base?w=900&h=1200&q=80&fm=jpg&fit=crop&crop=focalpoint&fp-x=0.5&fp-y=0.35&fp-z=1.7',
      '$base?w=900&h=1200&q=80&fm=jpg&fit=crop&crop=focalpoint&fp-x=0.5&fp-y=0.7&fp-z=2.2',
    ];
  }

  factory Clothing.fromMap(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    final size = (data['size'] as String?) ?? '-';
    return Clothing(
      id: id,
      title: (data['title'] as String?) ?? 'Sans titre',
      category: (data['category'] as String?) ?? ClothingCategories.fallback,
      size: size,
      brand: (data['brand'] as String?) ?? '-',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      image: (data['image'] as String?) ?? '',
      gender: (data['gender'] as String?) ?? Genders.women,
      sizes:
          (data['sizes'] as List<dynamic>?)?.whereType<String>().toList() ??
          const [],
      oldPrice: (data['oldPrice'] as num?)?.toDouble(),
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
    'gender': gender,
    if (sizes.isNotEmpty) 'sizes': sizes,
    if (oldPrice != null) 'oldPrice': oldPrice,
    if (createdBy != null) 'createdBy': createdBy,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}
