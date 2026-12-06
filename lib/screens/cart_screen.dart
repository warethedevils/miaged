import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../repositories/cart_repository.dart';
import '../state/session_controller.dart';
import '../utils/formatters.dart';
import '../widgets/clothing_image.dart';
import '../widgets/empty_state.dart';
import '../widgets/info_chip.dart';

/// US#4 : panier de l'utilisateur connecté.
///
/// Aucun bouton de paiement pour le moment (critère d'acceptance #4).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart});

  /// Contenu du panier, fourni par l'écran d'accueil (temps réel).
  final Stream<List<CartItem>> cart;

  Future<void> _remove(BuildContext context, CartItem item) async {
    final userId = context.read<SessionController>().user!.id;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<CartRepository>().remove(userId, item.id);
    } catch (error) {
      debugPrint('[MIAGED] Suppression du panier impossible : $error');
      messenger.showSnackBar(
        const SnackBar(content: Text('Suppression impossible, réessayez.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: StreamBuilder<List<CartItem>>(
        stream: cart,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.cloud_off,
              title: 'Impossible de charger le panier',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Votre panier est vide',
              message: 'Ajoutez des vêtements depuis l\'onglet « Acheter ».',
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => CartItemTile(
                    item: items[index],
                    onRemove: () => _remove(context, items[index]),
                  ),
                ),
              ),
              _TotalBar(total: cartTotal(items), count: items.length),
            ],
          );
        },
      ),
    );
  }
}

/// Ligne du panier : image, titre, taille, prix et croix de suppression.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 84,
              child: ClothingImage(
                item.image,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  InfoChip(label: 'Taille ${item.size}'),
                  const SizedBox(height: 6),
                  Text(
                    formatPrice(item.price),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Retirer du panier',
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.total, required this.count});

  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total général',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '$count article${count > 1 ? 's' : ''}',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
          const Spacer(),
          Text(
            formatPrice(total),
            key: const Key('cart-total'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800, color: colors.primary),
          ),
        ],
      ),
    );
  }
}
