import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'repositories/cart_repository.dart';
import 'repositories/clothing_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/login_screen.dart';
import 'services/clothing_classifier.dart';
import 'state/session_controller.dart';
import 'theme/app_theme.dart';

/// Racine de l'application : injection des dépendances et thème.
///
/// Les dépendances sont passées en paramètre pour pouvoir être remplacées
/// dans les tests (base Firestore simulée, faux classifieur IA).
class MiagedApp extends StatelessWidget {
  const MiagedApp({
    super.key,
    required this.firestore,
    required this.classifier,
  });

  final FirebaseFirestore firestore;
  final ClothingClassifier classifier;

  @override
  Widget build(BuildContext context) {
    final userRepository = UserRepository(firestore);
    return MultiProvider(
      providers: [
        Provider.value(value: userRepository),
        Provider(create: (_) => ClothingRepository(firestore)),
        Provider(create: (_) => CartRepository(firestore)),
        Provider.value(value: classifier),
        ChangeNotifierProvider(
          create: (_) => SessionController(userRepository),
        ),
      ],
      child: MaterialApp(
        title: LoginScreen.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fr', 'FR'),
        supportedLocales: const [Locale('fr', 'FR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const LoginScreen(),
      ),
    );
  }
}
