import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../repositories/cart_repository.dart';
import '../state/home_navigation.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import 'buy_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

/// Écran principal après connexion, avec la barre de navigation du bas
/// (US#2 : Acheter, Panier, Profil).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Ferme les écrans ouverts par-dessus et affiche l'onglet [index].
  static void openTab(BuildContext context, int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    context.read<HomeNavigation>().value = index;
  }

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Stream<List<CartItem>> _cart;

  @override
  void initState() {
    super.initState();
    final userId = context.read<SessionController>().user!.id;
    _cart = context.read<CartRepository>().watch(userId).asBroadcastStream();
    // Nouvelle session : on repart de l'onglet « Acheter ».
    context.read<HomeNavigation>().value = HomeNavigation.buyTab;
  }

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<HomeNavigation>();
    final currentIndex = navigation.value;
    return Scaffold(
      // IndexedStack conserve l'état (défilement, saisie) de chaque onglet.
      body: IndexedStack(
        index: currentIndex,
        children: [
          const BuyScreen(),
          CartScreen(cart: _cart),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: StreamBuilder<List<CartItem>>(
          stream: _cart,
          builder: (context, snapshot) {
            final count = snapshot.data?.length ?? 0;
            Widget cartIcon(IconData icon) => Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.sale,
              label: Text('$count'),
              child: Icon(icon),
            );
            return BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: (index) => navigation.value = index,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.attach_money),
                  label: 'Acheter',
                ),
                BottomNavigationBarItem(
                  icon: cartIcon(Icons.shopping_bag_outlined),
                  activeIcon: cartIcon(Icons.shopping_bag),
                  label: 'Panier',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
