import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'repositories/cart_repository.dart';
import 'repositories/clothing_repository.dart';
import 'repositories/order_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'services/clothing_classifier.dart';
import 'services/social_auth_service.dart';
import 'state/home_navigation.dart';
import 'state/session_controller.dart';
import 'state/settings_controller.dart';
import 'theme/app_theme.dart';

/// Racine de l'application : injection des dépendances et thème.
///
/// Les dépendances sont passées en paramètre pour pouvoir être remplacées
/// dans les tests (base Firestore simulée, faux classifieur IA…).
class MiagedApp extends StatelessWidget {
  const MiagedApp({
    super.key,
    required this.firestore,
    required this.classifier,
    required this.socialAuth,
    this.preferences,
    this.showSplash = true,
  });

  final FirebaseFirestore firestore;
  final ClothingClassifier classifier;
  final SocialAuthService socialAuth;

  /// Préférences locales (null : conservées en mémoire uniquement).
  final SharedPreferences? preferences;

  /// Affiche l'animation d'ouverture avant l'écran de connexion.
  final bool showSplash;

  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepository(firestore);
    return MultiProvider(
      providers: [
        Provider.value(value: userRepository),
        Provider(create: (_) => ClothingRepository(firestore)),
        Provider(create: (_) => CartRepository(firestore)),
        Provider(create: (_) => OrderRepository(firestore)),
        Provider<ClothingClassifier>.value(value: classifier),
        Provider<SocialAuthService>.value(value: socialAuth),
        ChangeNotifierProvider(
          create: (_) => SessionController(userRepository, socialAuth),
        ),
        ChangeNotifierProvider(create: (_) => SettingsController(preferences)),
        ChangeNotifierProvider(create: (_) => HomeNavigation()),
      ],
      child: MaterialApp(
        title: LoginScreen.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: showSplash ? const SplashScreen() : const LoginScreen(),
      ),
    );
  }
}
