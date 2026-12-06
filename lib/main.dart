import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/seed_data.dart';
import 'firebase_options.dart';
import 'services/clothing_classifier.dart';
import 'services/social_auth_service.dart';

/// Jeton de debug App Check (optionnel) :
/// `flutter run --dart-define=APP_CHECK_DEBUG_TOKEN=xxxx`.
const String _appCheckDebugToken = String.fromEnvironment(
  'APP_CHECK_DEBUG_TOKEN',
);

/// Clé de site reCAPTCHA v3 pour une version web publiée (optionnelle) :
/// `flutter build web --dart-define=RECAPTCHA_SITE_KEY=xxxx`.
const String _recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _activateAppCheck();

  final firestore = FirebaseFirestore.instance;
  await DatabaseSeeder(firestore).seedIfEmpty();
  final preferences = await SharedPreferences.getInstance();

  runApp(
    MiagedApp(
      firestore: firestore,
      classifier: GeminiClothingClassifier(),
      socialAuth: FirebaseSocialAuthService(),
      preferences: preferences,
    ),
  );
}

/// Firebase AI Logic exige App Check : en développement on utilise le
/// fournisseur de debug (le jeton s'affiche dans la console au premier
/// lancement et doit être enregistré dans la console Firebase).
Future<void> _activateAppCheck() async {
  final debugToken = _appCheckDebugToken.isEmpty ? null : _appCheckDebugToken;
  final useDebug = kDebugMode || _recaptchaSiteKey.isEmpty;
  try {
    await FirebaseAppCheck.instance.activate(
      providerWeb: useDebug
          ? WebDebugProvider(debugToken: debugToken)
          : ReCaptchaV3Provider(_recaptchaSiteKey),
      providerAndroid: useDebug
          ? AndroidDebugProvider(debugToken: debugToken)
          : const AndroidPlayIntegrityProvider(),
      providerApple: useDebug
          ? AppleDebugProvider(debugToken: debugToken)
          : const AppleDeviceCheckProvider(),
    );
  } catch (error) {
    // Sans App Check, seule la fonctionnalité IA sera indisponible.
    debugPrint('[MIAGED] App Check non activé : $error');
  }
}
