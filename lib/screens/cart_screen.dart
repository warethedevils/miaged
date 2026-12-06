import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../repositories/cart_repository.dart';
import '../state/home_navigation.dart';
import '../state/session_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/routes.dart';
import '../widgets/clothing_image.dart';
import '../widgets/empty_state.dart';
import 'checkout_screen.dart';

/// US#4 : panier de l'utilisateur connecté.
///
/// Version MVP : aucun bouton d'action en dehors des croix de suppression.
/// Le bouton « Commander » n'apparaît que si la commande est activée
/// dans le profil (voir [SettingsController.checkoutEnabled]).
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, required this.cart});

  /// Contenu du panier, fourni par l'écran d'accueil (temps réel).
  final Stream<List<CartItem>> cart;

  Future<void> _remove(BuildContext context, CartItem item) async {
    final userId = context.read<SessionController>().user!.id;
    try {
      await context.read<CartRepository>().remove(userId, item.id);
    } catch (error) {
      debugPrint('[MIAGED] Suppression du panier impossible : $error');
      if (context.mounted) {
        showMessage(context, 'Suppression impossible, réessayez.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkoutEnabled = context.watch<SettingsController>().checkoutEnabled;
    return StreamBuilder<List<CartItem>>(
      stream: cart,
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <CartItem>[];
        return Scaffold(
          appBar: AppBar(title: Text('PANIER (${items.length})')),
          body: Builder(
            builder: (context) {
              if (snapshot.hasError) {
                return const EmptyState(
                  icon: Icons.cloud_off,
                  title: 'Impossible de charger le panier',
                );
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                );
              }
              if (items.isEmpty) {
                return EmptyState(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Votre panier est vide',
                  message:
                      'Ajoutez des vêtements depuis l\'onglet « Acheter ».',
                  action: TextButton(
                    onPressed: () => context.read<HomeNavigation>().value =
                        HomeNavigation.buyTab,
                    child: const Text('DÉCOUVRIR LA COLLECTION'),
                  ),
                );
              }

              return Column(
                children: [
                  _FreeShippingBar(subtotal: cartTotal(items)),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(indent: 16, endIndent: 16),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              onDismissed: (_) => _remove(context, item),
                              background: Container(
                                color: AppColors.sale,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.white,
                                ),
                              ),
                              child: CartItemTile(
                                item: item,
                                onRemove: () => _remove(context, item),
                              ),
                            )
                            .animate(delay: (50 * index).ms)
                            .fadeIn(duration: 350.ms)
                            .slideX(begin: 0.05, curve: Curves.easeOutCubic);
                      },
                    ),
                  ),
                  _TotalBar(
                    total: cartTotal(items),
                    count: items.length,
                    onCheckout: checkoutEnabled
                        ? () =>
                              Navigator.of(context)
                                  .push(fadeRoute(CheckoutScreen(items: items)))
                        : null,
                  ),
                ],
              );
            },
          ),
        );
      },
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 92, height: 122, child: ClothingImage(item.image)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (item.brand.isNotEmpty)
                  Text(
                    item.brand.toUpperCase(),
                    style: AppTheme.label(
                      size: 10,
                      color: AppColors.muted,
                      letterSpacing: 1.8,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  item.title.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label(
                    size: 12,
                    letterSpacing: 0.8,
                    weight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Taille ${item.size}',
                  style: AppTheme.label(
                    size: 12,
                    color: AppColors.muted,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  formatPrice(item.price),
                  style: AppTheme.label(
                    size: 13,
                    weight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Retirer du panier',
            icon: const Icon(Icons.close, size: 20),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

/// Jauge animée indiquant le montant restant avant la livraison offerte.
class _FreeShippingBar extends StatelessWidget {
  const _FreeShippingBar({required this.subtotal});

  final double subtotal;

  @override
  Widget build(BuildContext context) {
    final threshold = DeliveryMethod.home.freeFrom!;
    final remaining = threshold - subtotal;
    final reached = remaining <= 0;
    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reached
                ? 'LIVRAISON À DOMICILE OFFERTE'
                : 'Plus que ${formatPrice(remaining)} pour la livraison offerte',
            style: AppTheme.label(
              size: 11,
              letterSpacing: reached ? 1.6 : 0.4,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(end: (subtotal / threshold).clamp(0, 1)),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 3,
              backgroundColor: AppColors.line,
              color: reached ? const Color(0xFF1F7A4D) : AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({required this.total, required this.count, this.onCheckout});

  final double total;
  final int count;

  /// `null` : bouton « Commander » masqué (version MVP).
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TOTAL GÉNÉRAL',
                    style: AppTheme.label(
                      size: 12,
                      weight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    '$count article${count > 1 ? 's' : ''} · TVA incluse',
                    style: AppTheme.label(
                      size: 11,
                      color: AppColors.muted,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(total),
                  child: Text(
                    formatPrice(total),
                    key: const Key('cart-total'),
                    style: AppTheme.label(
                      size: 18,
                      weight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (onCheckout != null) ...[
            const SizedBox(height: 14),
            FilledButton(onPressed: onCheckout, child: const Text('COMMANDER')),
          ],
        ],
      ),
    );
  }
}
