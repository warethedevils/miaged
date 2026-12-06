import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

/// Accès à la collection `clothes`.
class ClothingRepository {
  ClothingRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _clothes =>
      _firestore.collection('clothes');

  /// Liste de tous les vêtements, mise à jour en temps réel,
  /// les plus récents en premier.
  Stream<List<Clothing>> watchAll() {
    return _clothes.snapshots().map((snapshot) {
      final clothes = snapshot.docs.map(Clothing.fromSnapshot).toList();
      clothes.sort((a, b) {
        final dateA = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final dateB = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return dateB.compareTo(dateA);
      });
      return clothes;
    });
  }

  /// Ajoute un nouveau vêtement et retourne son identifiant.
  Future<String> add(Clothing clothing) async {
    final ref = await _clothes.add(clothing.toMap());
    return ref.id;
  }
}
