import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/app.dart';
import 'package:miaged/data/seed_data.dart';
import 'package:miaged/models/clothing.dart';
import 'package:miaged/services/clothing_classifier.dart';
import 'package:miaged/services/social_auth_service.dart';
import 'package:miaged/theme/app_theme.dart';

class _FakeClassifier implements ClothingClassifier {
  @override
  Future<ClothingAnalysis> analyze(
    Uint8List imageBytes,
    String mimeType,
  ) async => const ClothingAnalysis(isClothing: true, category: 'Pantalon');
}

class _FakeSocialAuth implements SocialAuthService {
  @override
  Future<SocialIdentity?> signInWithGoogle() async => const SocialIdentity(
    uid: 'google-uid',
    email: 'yasmine@gmail.com',
    displayName: 'Yasmine B.',
    provider: 'google',
  );

  @override
  Future<SocialIdentity?> signInWithApple() async => null; // Fenêtre fermée.

  @override
  Future<void> signOut() async {}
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
      gender: Genders.women,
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
      gender: Genders.men,
      size: 'S–L',
      sizes: const ['S', 'M', 'L'],
      brand: 'Uniqlo',
      price: 14.90,
      oldPrice: 19.90,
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
  // Grand écran : tous les éléments sont visibles sans défiler.
  tester.view.physicalSize = const Size(1080, 4200);
  tester.view.devicePixelRatio = 2.5;
  // Animations en boucle désactivées (carrousel, bandeau défilant…).
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    MiagedApp(
      firestore: firestore,
      classifier: _FakeClassifier(),
      socialAuth: _FakeSocialAuth(),
      showSplash: false,
    ),
  );
  await _settle(tester);
}

/// Laisse se terminer les animations, y compris les apparitions différées
/// (flutter_animate) qui reposent sur des minuteries.
Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester, String login, String password) async {
  await tester.enterText(find.byKey(const Key('login-field')), login);
  await tester.enterText(find.byKey(const Key('password-field')), password);
  await tester.tap(find.text('Se connecter'));
  await _settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await _settle(tester);
}

/// Ajoute le premier vêtement (taille unique) au panier depuis sa fiche.
Future<void> _addJeanToCart(WidgetTester tester) async {
  await _tap(tester, find.text('JEAN DROIT BRUT'));
  await _tap(tester, find.text('Ajouter au panier'));
  // Laisse passer l'animation « Ajouté » et la notification.
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Retour'));
}

void main() {
  setUp(() => AppTheme.useGoogleFonts = false);

  testWidgets('US#1 : écran de connexion conforme', (tester) async {
    await _pumpApp(tester, await _buildDatabase());

    expect(find.text('MIAGED'), findsWidgets);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Continuer avec Google'), findsOneWidget);
    expect(find.text('Continuer avec Apple'), findsOneWidget);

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

  testWidgets('Inscription : le compte est créé en base puis connecté', (
    tester,
  ) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);

    await _tap(tester, find.text('CRÉER UN COMPTE'));
    await tester.enterText(find.byKey(const Key('register-login')), 'nadia');
    await tester.enterText(
      find.byKey(const Key('register-password')),
      'secret1',
    );
    await tester.enterText(
      find.byKey(const Key('register-confirm')),
      'secret1',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Adresse'),
      '1 rue de la Paix',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Code postal'),
      '75002',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Ville'),
      'Paris',
    );
    await _tap(tester, find.byType(Checkbox));
    await _tap(tester, find.byKey(const Key('register-submit')));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(find.text('Acheter'), findsWidgets);
    final doc = await firestore.collection('users').doc('nadia').get();
    expect(doc.data()?['city'], 'Paris');
  });

  testWidgets('Connexion Google : profil créé, Apple annulé sans erreur', (
    tester,
  ) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);

    await _tap(tester, find.text('Continuer avec Apple'));
    expect(find.text('Se connecter'), findsOneWidget);

    await _tap(tester, find.text('Continuer avec Google'));
    expect(find.text('Acheter'), findsWidgets);
    final doc = await firestore.collection('users').doc('google-uid').get();
    expect(doc.data()?['login'], 'yasmine@gmail.com');
  });

  testWidgets('US#2 à US#5 : parcours complet (version MVP)', (tester) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);
    await _login(tester, 'user1', 'password1');

    // US#2 : liste + barre de navigation (rayon Femme par défaut).
    expect(find.text('Acheter'), findsWidgets);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('JEAN DROIT BRUT'), findsOneWidget);
    expect(find.text('Taille 42'), findsOneWidget);
    expect(find.text('89,90 €'), findsOneWidget);
    expect(find.text('T-SHIRT BLANC'), findsNothing);

    // Rayons Homme et Soldes.
    await _tap(tester, find.text('HOMME'));
    expect(find.text('T-SHIRT BLANC'), findsOneWidget);
    await _tap(tester, find.text('SOLDES'));
    expect(find.text('T-SHIRT BLANC'), findsOneWidget);
    expect(find.text('JEAN DROIT BRUT'), findsNothing);
    await _tap(tester, find.text('FEMME'));

    // US#3 : détail puis ajout au panier.
    await _tap(tester, find.text('JEAN DROIT BRUT'));
    expect(find.text('Jean droit brut'), findsOneWidget);
    expect(find.text('PANTALON'), findsOneWidget);
    expect(find.text('DIESEL'), findsOneWidget);
    await _tap(tester, find.text('Retour'));
    await _addJeanToCart(tester);
    final cart = await firestore
        .collection('users')
        .doc('user1')
        .collection('cart')
        .get();
    expect(cart.docs, hasLength(1));
    expect(cart.docs.single.data()['size'], '42');

    // US#4 : panier, total, suppression ; pas de bouton « Commander » (MVP).
    await _tap(tester, find.text('Panier'));
    expect(
      tester.widget<Text>(find.byKey(const Key('cart-total'))).data,
      '89,90 €',
    );
    expect(find.text('COMMANDER'), findsNothing);
    await _tap(tester, find.byTooltip('Retirer du panier'));
    expect(find.text('Votre panier est vide'), findsOneWidget);

    // US#5 : profil, modification puis déconnexion.
    await _tap(tester, find.text('Profil'));
    expect(find.text('Promenade des Anglais'), findsOneWidget);
    expect(find.text('06000'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nice'),
      'Antibes',
    );
    await _tap(tester, find.text('Valider'));
    final user = await firestore.collection('users').doc('user1').get();
    expect(user.data()!['city'], 'Antibes');

    await _tap(tester, find.text('Se déconnecter'));
    expect(find.text('Se connecter'), findsOneWidget);
  });

  testWidgets('Taille à choisir avant l\'ajout au panier', (tester) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);
    await _login(tester, 'user1', 'password1');

    await _tap(tester, find.text('HOMME'));
    await _tap(tester, find.text('T-SHIRT BLANC'));
    await _tap(tester, find.text('Ajouter au panier'));
    expect(find.text('SÉLECTIONNEZ UNE TAILLE'), findsOneWidget);
    await _tap(tester, find.text('M').last);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    final cart = await firestore
        .collection('users')
        .doc('user1')
        .collection('cart')
        .get();
    expect(cart.docs.single.data()['size'], 'M');
  });

  testWidgets('Commande : livraison, paiement simulé et confirmation', (
    tester,
  ) async {
    final firestore = await _buildDatabase();
    await _pumpApp(tester, firestore);
    await _login(tester, 'user1', 'password1');
    await _addJeanToCart(tester);

    // Active la commande depuis le profil.
    await _tap(tester, find.text('Profil'));
    await _tap(tester, find.byType(Switch));

    await _tap(tester, find.text('Panier'));
    await _tap(tester, find.text('COMMANDER'));
    expect(
      find.text('OÙ VOULEZ-VOUS RECEVOIR VOTRE COMMANDE ?'),
      findsOneWidget,
    );
    await _tap(tester, find.text('RETRAIT EN MAGASIN'));
    await _tap(tester, find.byKey(const Key('checkout-next')));

    // Carte refusée si le numéro est invalide.
    await tester.enterText(
      find.byKey(const Key('card-number')),
      '4242424242424241',
    );
    await tester.enterText(find.byKey(const Key('card-holder')), 'Test');
    await tester.enterText(find.byKey(const Key('card-expiry')), '1230');
    await tester.enterText(find.byKey(const Key('card-cvv')), '123');
    await _tap(tester, find.byKey(const Key('checkout-next')));
    expect(find.text('Numéro de carte invalide'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('card-number')),
      '4242424242424242',
    );
    await _tap(tester, find.byKey(const Key('checkout-next')));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.textContaining('Merci pour'), findsOneWidget);
    final orders = await firestore
        .collection('users')
        .doc('user1')
        .collection('orders')
        .get();
    expect(orders.docs, hasLength(1));
    expect(orders.docs.single.data()['paymentDetail'], 'Visa •••• 4242');
    expect(orders.docs.single.data()['delivery'], 'store');
    final cart = await firestore
        .collection('users')
        .doc('user1')
        .collection('cart')
        .get();
    expect(cart.docs, isEmpty);

    // Aucune donnée sensible de carte n'est enregistrée.
    expect(
      orders.docs.single.data().toString(),
      isNot(contains('4242424242424242')),
    );
  });
}
