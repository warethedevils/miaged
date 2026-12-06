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

String _unsplash(String photoId) =>
    'https://images.unsplash.com/photo-$photoId?w=800&q=80&fm=jpg&fit=crop';

/// Catalogue initial (photos Unsplash, licence libre).
final List<Clothing> seedClothes =
    [
      (
        'T-shirt blanc essentiel',
        'Haut',
        'M',
        'Uniqlo',
        14.90,
        '1521572163474-6864f9cf17ab',
      ),
      (
        'Perfecto en cuir noir',
        'Veste',
        'L',
        'Schott',
        189.00,
        '1551028719-00167b16eac5',
      ),
      (
        'Sweat à capuche gris chiné',
        'Pull',
        'L',
        'Champion',
        45.00,
        '1556821840-3a63f95609a7',
      ),
      (
        'Chino beige slim',
        'Pantalon',
        '42',
        'Dockers',
        39.99,
        '1473966968600-fa801b869a1a',
      ),
      (
        'Short en jean destroy',
        'Short',
        '38',
        "Levi's",
        29.50,
        '1591195853828-11db59a44f6b',
      ),
      (
        'Chemise en jean à motifs',
        'Chemise',
        'S',
        'Zara',
        25.99,
        '1596755094514-f87e34085b2c',
      ),
      (
        'Bomber camel',
        'Veste',
        'M',
        'Alpha Industries',
        79.00,
        '1591047139829-d91aecb6caea',
      ),
      (
        'Trench ceinturé camel',
        'Manteau',
        '38',
        'Mango',
        119.00,
        '1539533018447-63fcce2678e3',
      ),
      (
        'T-shirt imprimé « Original »',
        'Haut',
        'XL',
        'Bershka',
        17.99,
        '1576566588028-4147f3842f27',
      ),
      (
        'Jogger fluide rose poudré',
        'Pantalon',
        'S',
        'H&M',
        22.99,
        '1594633312681-425c7b97ccd1',
      ),
      (
        'Poncho en crochet écru',
        'Pull',
        'TU',
        'Sézane',
        65.00,
        '1434389677669-e08b4cac3105',
      ),
      (
        'Jean droit brut',
        'Pantalon',
        '44',
        'Diesel',
        89.90,
        '1624378439575-d8705ad7ae80',
      ),
    ].indexed.map((entry) {
      final (index, (title, category, size, brand, price, photoId)) = entry;
      return Clothing(
        id: 'seed-${index + 1}',
        title: title,
        category: category,
        size: size,
        brand: brand,
        price: price,
        image: _unsplash(photoId),
        // Dates décroissantes pour conserver l'ordre ci-dessus dans la liste.
        createdAt: DateTime(2026, 1, 1).subtract(Duration(days: index)),
      );
    }).toList();

/// Remplit la base au premier lancement (si elle est vide), afin que
/// l'application soit utilisable immédiatement sur un nouveau projet Firebase.
class DatabaseSeeder {
  DatabaseSeeder(this._firestore);

  final FirebaseFirestore _firestore;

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

      final clothes = _firestore.collection('clothes');
      final existing = await clothes.limit(1).get();
      if (existing.docs.isEmpty) {
        for (final clothing in seedClothes) {
          batch.set(clothes.doc(clothing.id), clothing.toMap());
          writes++;
        }
      }

      if (writes > 0) {
        await batch.commit();
        developer.log('$writes documents initiaux créés.', name: 'MIAGED.seed');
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
