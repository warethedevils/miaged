import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/data/seed_data.dart';
import 'package:miaged/models/app_user.dart';
import 'package:miaged/models/cart_item.dart';
import 'package:miaged/repositories/cart_repository.dart';
import 'package:miaged/repositories/clothing_repository.dart';
import 'package:miaged/repositories/user_repository.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    await DatabaseSeeder(firestore).seedIfEmpty();
  });

  group('UserRepository.authenticate', () {
    test('connecte un utilisateur existant', () async {
      final user = await UserRepository(firestore)
          .authenticate('user1', 'password1');
      expect(user, isNotNull);
      expect(user!.city, 'Nice');
    });

    test('refuse un mauvais mot de passe', () async {
      expect(
        await UserRepository(firestore).authenticate('user1', 'oups'),
        isNull,
      );
    });

    test('refuse un utilisateur inconnu', () async {
      expect(
        await UserRepository(firestore).authenticate('inconnu', 'x'),
        isNull,
      );
    });

    test('refuse des champs vides sans lever d\'exception', () async {
      expect(await UserRepository(firestore).authenticate('', ''), isNull);
    });

    test('trouve aussi un utilisateur par son champ login', () async {
      await firestore
          .collection('users')
          .doc('auto-id')
          .set(
            const AppUser(
              id: 'auto-id',
              login: 'alice',
              password: 'secret',
            ).toMap(),
          );
      final user = await UserRepository(firestore)
          .authenticate('alice', 'secret');
      expect(user?.id, 'auto-id');
    });
  });

  test('UserRepository.update enregistre le profil', () async {
    final repository = UserRepository(firestore);
    final user = (await repository.fetch('user1'))!;
    await repository.update(user.copyWith(city: 'Rabat', postalCode: '10000'));

    final updated = await repository.fetch('user1');
    expect(updated!.city, 'Rabat');
    expect(updated.postalCode, '10000');
    expect(updated.login, 'user1');
  });

  test('le seeder ne duplique pas les données', () async {
    await DatabaseSeeder(firestore).seedIfEmpty();
    final clothes = await firestore.collection('clothes').get();
    expect(clothes.docs, hasLength(seedClothes.length));
  });

  test(
    'ClothingRepository.watchAll trie du plus récent au plus ancien',
    () async {
      final clothes = await ClothingRepository(firestore).watchAll().first;
      expect(clothes.first.title, seedClothes.first.title);
      expect(clothes.last.title, seedClothes.last.title);
    },
  );

  test('CartRepository ajoute, retire et calcule le total', () async {
    final cart = CartRepository(firestore);
    await cart.add('user1', seedClothes[0]); // 14,90 €
    await cart.add('user1', seedClothes[3]); // 39,99 €

    var items = await cart.watch('user1').first;
    expect(items, hasLength(2));
    expect(cartTotal(items), closeTo(54.89, 0.001));

    await cart.remove('user1', items.first.id);
    items = await cart.watch('user1').first;
    expect(items, hasLength(1));
    expect(cartTotal(items), closeTo(39.99, 0.001));

    // Le panier d'un autre utilisateur n'est pas affecté.
    expect(await cart.watch('user2').first, isEmpty);
  });
}
