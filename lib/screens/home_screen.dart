import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../repositories/cart_repository.dart';
import '../state/session_controller.dart';
import 'buy_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

/// Écran principal après connexion, avec la barre de navigation du bas
/// (US#2 : Acheter, Panier, Profil).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final Stream<List<CartItem>> _cart;

  @override
  void initState() {
    super.initState();
    final userId = context.read<SessionController>().user!.id;
    _cart = context.read<CartRepository>().watch(userId).asBroadcastStream();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack conserve l'état (défilement, saisie) de chaque onglet.
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const BuyScreen(),
          CartScreen(cart: _cart),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: StreamBuilder<List<CartItem>>(
        stream: _cart,
        builder: (context, snapshot) {
          final count = snapshot.data?.length ?? 0;
          return BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.attach_money),
                label: 'Acheter',
              ),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_basket_outlined),
                ),
                activeIcon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_basket),
                ),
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
    );
  }
}
