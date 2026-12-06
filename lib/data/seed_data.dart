import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';

/// Comptes de démonstration (indiqués aussi dans le README).
const List<AppUser> seedUsers = [
  AppUser(
    id: 'user1',
    login: 'user1',
    password: 'password1',
    birthday: '12/12/1993',
    address: 'Promenade des Anglais',
    postalCode: '06000',
    city: 'Nice',
  ),
  AppUser(
    id: 'user2',
    login: 'user2',
    password: 'password2',
    birthday: '05/03/2001',
    address: '12 boulevard Zerktouni',
    postalCode: '20000',
    city: 'Casablanca',
  ),
];

/// URL d'une photo Unsplash (licence libre) recadrée au format portrait.
String unsplashPhoto(String photoId, {int width = 900}) =>
    'https://images.unsplash.com/photo-$photoId'
    '?w=$width&h=${(width * 4 / 3).round()}&q=80&fm=jpg&fit=crop&crop=faces,center';

/// Photos des bannières animées de l'accueil, par rayon.
const Map<String, List<String>> heroPhotos = {
  Genders.women: [
    '1485968579580-b6d095142e6e',
    '1483985988355-763728e1935b',
    '1515372039744-b8f02a3ae446',
  ],
  Genders.men: [
    '1520975916090-3105956dac38',
    '1488161628813-04466f872be2',
    '1507679799987-c73779587ccf',
  ],
  'Soldes': ['1529139574466-a303027c1d8b', '1509631179647-0177331693ae'],
};

/// Photo d'ambiance de l'écran de connexion.
const String loginBackgroundPhoto = '1445205170230-053b83016050';

const _letterSizes = ['XS', 'S', 'M', 'L', 'XL'];
const _womenSizes = ['34', '36', '38', '40', '42'];
const _menSizes = ['38', '40', '42', '44', '46'];

typedef _Seed = (
  String title,
  String category,
  String gender,
  String brand,
  double price,
  double? oldPrice,
  List<String> sizes,
  String photoId,
);

const List<_Seed> _catalogue = [
  // ── Femme ──
  (
    'Manteau à carreaux',
    'Manteau',
    Genders.women,
    'Sézane',
    129.00,
    179.00,
    _letterSizes,
    '1485968579580-b6d095142e6e',
  ),
  (
    'Trench ceinturé camel',
    'Manteau',
    Genders.women,
    'Mango',
    119.00,
    null,
    _letterSizes,
    '1539533018447-63fcce2678e3',
  ),
  (
    'Robe portefeuille fleurie',
    'Robe',
    Genders.women,
    'Rouje',
    49.95,
    null,
    _womenSizes,
    '1496747611176-843222e1e57c',
  ),
  (
    'Robe blanche à volants',
    'Robe',
    Genders.women,
    'Mango',
    39.99,
    59.99,
    _letterSizes,
    '1515372039744-b8f02a3ae446',
  ),
  (
    'Pantalon large rayé',
    'Pantalon',
    Genders.women,
    'Sandro',
    35.99,
    null,
    _womenSizes,
    '1509631179647-0177331693ae',
  ),
  (
    'Jupe plissée sable',
    'Jupe',
    Genders.women,
    'Claudie Pierlot',
    45.95,
    65.95,
    _womenSizes,
    '1551163943-3f6a855d1153',
  ),
  (
    'Chemise brodée blanche',
    'Chemise',
    Genders.women,
    'Sézane',
    32.99,
    null,
    _letterSizes,
    '1564257631407-4deb1f99d992',
  ),
  (
    'T-shirt imprimé blanc',
    'Haut',
    Genders.women,
    'Levi\'s',
    15.99,
    null,
    _letterSizes,
    '1554568218-0f1715e72254',
  ),
  (
    'Brassière côtelée verte',
    'Haut',
    Genders.women,
    'Calvin Klein',
    12.99,
    19.99,
    _letterSizes,
    '1469334031218-e382a71b716b',
  ),
  (
    'Jogger fluide rose poudré',
    'Pantalon',
    Genders.women,
    'H&M',
    22.99,
    null,
    _letterSizes,
    '1594633312681-425c7b97ccd1',
  ),
  (
    'Poncho en crochet écru',
    'Pull',
    Genders.women,
    'Sézane',
    45.00,
    65.00,
    ['TU'],
    '1434389677669-e08b4cac3105',
  ),
  (
    'Robe longue rouge',
    'Robe',
    Genders.women,
    'Rouje',
    79.95,
    null,
    _womenSizes,
    '1595777457583-95e059d581b8',
  ),
  (
    'Short en jean destroy',
    'Short',
    Genders.women,
    'Levi\'s',
    29.50,
    null,
    _womenSizes,
    '1591195853828-11db59a44f6b',
  ),
  // ── Homme ──
  (
    'Perfecto en cuir noir',
    'Veste',
    Genders.men,
    'Schott',
    189.00,
    249.00,
    _letterSizes,
    '1551028719-00167b16eac5',
  ),
  (
    'Blouson en cuir cognac',
    'Veste',
    Genders.men,
    'Schott',
    159.00,
    null,
    _letterSizes,
    '1487222477894-8943e31ef7b2',
  ),
  (
    'T-shirt blanc essentiel',
    'Haut',
    Genders.men,
    'Uniqlo',
    14.90,
    null,
    _letterSizes,
    '1521572163474-6864f9cf17ab',
  ),
  (
    'Sweat à capuche gris chiné',
    'Pull',
    Genders.men,
    'Champion',
    45.00,
    null,
    _letterSizes,
    '1556821840-3a63f95609a7',
  ),
  (
    'Chino beige slim',
    'Pantalon',
    Genders.men,
    'Dockers',
    39.99,
    49.99,
    _menSizes,
    '1473966968600-fa801b869a1a',
  ),
  (
    'Chemise en jean à motifs',
    'Chemise',
    Genders.men,
    'Levi\'s',
    25.99,
    null,
    _letterSizes,
    '1596755094514-f87e34085b2c',
  ),
  (
    'Bomber camel',
    'Veste',
    Genders.men,
    'Alpha Industries',
    79.00,
    null,
    _letterSizes,
    '1591047139829-d91aecb6caea',
  ),
  (
    'T-shirt imprimé « Original »',
    'Haut',
    Genders.men,
    'Carhartt',
    17.99,
    24.99,
    _letterSizes,
    '1576566588028-4147f3842f27',
  ),
  (
    'Jean droit brut',
    'Pantalon',
    Genders.men,
    'Diesel',
    89.90,
    null,
    _menSizes,
    '1624378439575-d8705ad7ae80',
  ),
  (
    'Costume bleu ajusté',
    'Veste',
    Genders.men,
    'Hugo Boss',
    199.00,
    null,
    _menSizes,
    '1617137968427-85924c800a22',
  ),
  (
    'Pull col rond rose pâle',
    'Pull',
    Genders.men,
    'Uniqlo',
    39.95,
    55.95,
    _letterSizes,
    '1516826957135-700dedea698c',
  ),
  (
    'T-shirt noir graphique',
    'Haut',
    Genders.men,
    'Obey',
    19.99,
    null,
    _letterSizes,
    '1618354691373-d851c5c3a990',
  ),
];

/// Catalogue initial.
final List<Clothing> seedClothes = [
  for (final (index, item) in _catalogue.indexed)
    Clothing(
      id: 'seed-${index + 1}',
      title: item.$1,
      category: item.$2,
      gender: item.$3,
      brand: item.$4,
      price: item.$5,
      oldPrice: item.$6,
      sizes: item.$7,
      size: item.$7.length == 1
          ? item.$7.first
          : '${item.$7.first}–${item.$7.last}',
      image: unsplashPhoto(item.$8),
      // Dates décroissantes pour conserver l'ordre ci-dessus dans la liste.
      createdAt: DateTime(2026, 1, 1).subtract(Duration(hours: index)),
    ),
];

/// Remplit la base au premier lancement (ou met à jour le catalogue de
/// démonstration quand sa version change), afin que l'application soit
/// utilisable immédiatement sur un nouveau projet Firebase.
class DatabaseSeeder {
  DatabaseSeeder(this._firestore);

  final FirebaseFirestore _firestore;

  /// À incrémenter quand le catalogue de démonstration change.
  static const int catalogueVersion = 2;

  Future<void> seedIfEmpty() async {
    try {
      final batch = _firestore.batch();
      var writes = 0;

      final users = _firestore.collection('users');
      for (final user in seedUsers) {
        final doc = await users.doc(user.id).get();
        if (!doc.exists) {
          batch.set(users.doc(user.id), user.toMap());
          writes++;
        }
      }

      final meta = _firestore.collection('meta').doc('catalogue');
      final version = ((await meta.get()).data()?['version'] as int?) ?? 0;
      if (version < catalogueVersion) {
        final clothes = _firestore.collection('clothes');
        for (final clothing in seedClothes) {
          batch.set(clothes.doc(clothing.id), clothing.toMap());
          writes++;
        }
        batch.set(meta, {'version': catalogueVersion});
        writes++;
      }

      if (writes > 0) {
        await batch.commit();
        developer.log(
          '$writes documents initiaux écrits.',
          name: 'MIAGED.seed',
        );
      }
    } catch (error) {
      // L'application reste utilisable même si l'initialisation échoue
      // (règles Firestore restrictives, hors ligne…).
      developer.log(
        'Initialisation ignorée',
        name: 'MIAGED.seed',
        error: error,
      );
    }
  }
}
