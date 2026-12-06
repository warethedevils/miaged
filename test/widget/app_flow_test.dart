import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/app.dart';
import 'package:miaged/data/seed_data.dart';
import 'package:miaged/models/clothing.dart';
import 'package:miaged/services/clothing_classifier.dart';

class _FakeClassifier implements ClothingClassifier {
  @override
  Future<ClothingAnalysis> analyze(
    Uint8List imageBytes,
    String mimeType,
  ) async => const ClothingAnalysis(isClothing: true, category: 'Pantalon');
}

/// Base simulée avec les deux comptes de démo et deux vêtements sans image
/// réseau (les tests n'ont pas accès à internet).
Future<FakeFirebaseFirestore> _buildDatabase() async {
  final firestore = FakeFirebaseFirestore();
  for (final user in seedUsers) {
    await firestore.collection('users').doc(user.id).set(user.toMap());
  }
  final clothes = [
    Clothing(
      id: 'c1',
      title: 'Jean droit brut',
      category: 'Pantalon',
      size: '42',
      brand: 'Diesel',
      price: 89.90,
      image: '',
      createdAt: DateTime(2026, 1, 2),
    ),
    Clothing(
      id: 'c2',
      title: 'T-shirt blanc',
      category: 'Haut',
      size: 'M',
      brand: 'Uniqlo',
      price: 14.90,
      image: '',
      createdAt: DateTime(2026, 1, 1),
    ),
  ];
  for (final clothing in clothes) {
    await firestore
        .collection('clothes')
        .doc(clothing.id)
        .set(clothing.toMap());
  }
  return firestore;
}

Future<void> _pumpApp(
  WidgetTester tester,
  FakeFirebaseFirestore firestore,
) async {
  tester.view.physicalSize = const Size(1080, 2200);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MiagedApp(firestore: firestore, classifier: _FakeClassifier()),
  );
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester, String login, String password) async {
  await tester.enterText(find.byKey(const Key('login-field')), login);
  await tester.enterText(find.byKey(const Key('password-field')), password);
  await tester.tap(find.text('Se connecter'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('US#1 : écran de connexion conforme', (tester) async {
    await _pumpApp(tester, await _buildDatabase());

    expect(find.text('MIAGED'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);

    final password = tester.widget<TextField>(
      find.byKey(const Key('password-field')),
    );
    expect(password.obscureText, isTrue);
  });

  testWidgets(
    'US#1 : champs vides ou mauvais identifiants → on reste sur le login',
    (tester) async {
      await _pumpApp(tester, await _buildDatabase());

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('Se connecter'), findsOneWidget);

      await _login(tester, 'user1', 'mauvais');
      expect(find.text('Se connecter'), findsOneWidget);
      expect(find.text('Login ou mot de passe incorrect.'), findsOneWidget);
    },
  );

  testWidgets('US#2 à US#5 : parcours complet', (tester) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);
    await _login(tester, 'user1', 'password1');

    // US#2 : liste + barre de navigation.
    expect(find.text('Acheter'), findsWidgets);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Jean droit brut'), findsOneWidget);
    expect(find.text('Taille 42'), findsOneWidget);
    expect(find.text('89,90 €'), findsOneWidget);

    // US#3 : détail puis ajout au panier.
    await tester.tap(find.text('Jean droit brut'));
    await tester.pumpAndSettle();
    expect(find.text('Pantalon'), findsOneWidget);
    expect(find.text('Diesel'), findsOneWidget);
    await tester.tap(find.text('Ajouter au panier'));
    await tester.pumpAndSettle();
    final cart = await firestore
        .collection('users')
        .doc('user1')
        .collection('cart')
        .get();
    expect(cart.docs, hasLength(1));
    await tester.tap(find.text('Retour'));
    await tester.pumpAndSettle();

    // US#4 : panier, total et suppression.
    await tester.tap(find.text('Panier'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cart-total')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('cart-total'))).data,
      '89,90 €',
    );
    await tester.tap(find.byTooltip('Retirer du panier'));
    await tester.pumpAndSettle();
    expect(find.text('Votre panier est vide'), findsOneWidget);

    // US#5 : profil puis déconnexion.
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Promenade des Anglais'), findsOneWidget);
    expect(find.text('06000'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nice'),
      'Antibes',
    );
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    final user = await firestore.collection('users').doc('user1').get();
    expect(user.data()!['city'], 'Antibes');

    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
