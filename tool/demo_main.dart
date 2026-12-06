// Mode démo hors-ligne : lance l'application avec une base Firestore simulée
// (en mémoire), un classifieur IA factice et une connexion Google/Apple
// simulée, sans projet Firebase.
//
//   flutter run -d chrome -t tool/demo_main.dart
//
// Pratique pour tester l'interface ; les données sont perdues à la fermeture.
import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:miaged/app.dart';
import 'package:miaged/data/seed_data.dart';
import 'package:miaged/services/clothing_classifier.dart';
import 'package:miaged/services/social_auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _DemoClassifier implements ClothingClassifier {
  @override
  Future<ClothingAnalysis> analyze(
    Uint8List imageBytes,
    String mimeType,
  ) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    return const ClothingAnalysis(
      isClothing: true,
      category: 'Haut',
      suggestedTitle: 'Vêtement de démonstration',
    );
  }
}

class _DemoSocialAuth implements SocialAuthService {
  Future<SocialIdentity> _fake(String provider) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return SocialIdentity(
      uid: 'demo-$provider',
      email: 'demo.$provider@miaged.app',
      displayName: provider == 'apple' ? 'Camille Apple' : 'Yasmine Google',
      provider: provider,
    );
  }

  @override
  Future<SocialIdentity?> signInWithGoogle() => _fake('google');

  @override
  Future<SocialIdentity?> signInWithApple() => _fake('apple');

  @override
  Future<void> signOut() async {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final firestore = FakeFirebaseFirestore();
  await DatabaseSeeder(firestore).seedIfEmpty();
  runApp(
    MiagedApp(
      firestore: firestore,
      classifier: _DemoClassifier(),
      socialAuth: _DemoSocialAuth(),
      preferences: await SharedPreferences.getInstance(),
    ),
  );
}
