import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/seed_data.dart';
import '../models/cart_item.dart';
import '../models/clothing.dart';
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
import '../widgets/ken_burns_image.dart';
import '../widgets/miaged_logo.dart';
import '../widgets/shop_chrome.dart';
import 'checkout_screen.dart';

/// US#4 : panier de l'utilisateur connecté.
///
/// Même habillage que la page « Acheter » (en-tête MIAGED, bandeau
/// défilant, photos 3:4, titres en majuscules).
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
          appBar: AppBar(
            toolbarHeight: 56,
            title: const MiagedWordmark(size: 22),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: SizedBox(
                height: 44,
                child: Center(
                  child: HeaderTab(
                    label: 'PANIER (${items.length})',
                    selected: true,
                  ),
                ),
              ),
            ),
          ),
          body: Column(
            children: [
              const PromoMarquee(),
              Expanded(
                child: Builder(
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
                    if (items.isEmpty) return const _EmptyCart();
                    return _CartContent(
                      items: items,
                      onRemove: (item) => _remove(context, item),
                    );
                  },
                ),
              ),
              if (items.isNotEmpty)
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
          ),
        );
      },
    );
  }
}

class _CartContent extends StatelessWidget {
  const _CartContent({required this.items, required this.onRemove});

  final List<CartItem> items;
  final ValueChanged<CartItem> onRemove;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // Titre éditorial, comme les bannières de la page « Acheter ».
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 26, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    [
                          Text(
                            'VOTRE SÉLECTION',
                            style: AppTheme.label(
                              size: 11,
                              color: AppColors.muted,
                              letterSpacing: 4,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Mon panier', style: AppTheme.display(size: 40)),
                          const SizedBox(height: 10),
                          Text(
                            '${items.length} ARTICLE${items.length > 1 ? 'S' : ''}',
                            style: AppTheme.label(
                              size: 10,
                              color: AppColors.muted,
                              letterSpacing: 2,
                            ),
                          ),
                        ]
                        .animate(interval: 90.ms)
                        .fadeIn(duration: 500.ms)
                        .slideY(begin: 0.3, curve: Curves.easeOutCubic),
              ),
            ),
            _FreeShippingBar(subtotal: cartTotal(items)),
            const Divider(),
            for (final (index, item) in items.indexed) ...[
              Dismissible(
                    key: ValueKey(item.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => onRemove(item),
                    background: Container(
                      color: AppColors.ink,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      child: Text(
                        'RETIRER',
                        style: AppTheme.label(
                          size: 12,
                          color: Colors.white,
                          weight: FontWeight.w700,
                          letterSpacing: 2.4,
                        ),
                      ),
                    ),
                    child: CartItemTile(
                      item: item,
                      onRemove: () => onRemove(item),
                    ),
                  )
                  .animate(delay: (70 * index).ms)
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.12, curve: Curves.easeOutCubic),
              const Divider(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ligne du panier : grande photo 3:4, marque, nom, taille choisie, prix
/// et croix de suppression à droite.
class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  static const double _imageWidth = 112;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 4, 16),
      child: SizedBox(
        height: _imageWidth * 4 / 3,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: _imageWidth, child: ClothingImage(item.image)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.brand.isNotEmpty)
                    Text(
                      item.brand.toUpperCase(),
                      style: AppTheme.label(
                        size: 10,
                        color: AppColors.muted,
                        letterSpacing: 2,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    item.title.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.label(size: 12, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'TAILLE',
                        style: AppTheme.label(
                          size: 10,
                          color: AppColors.muted,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        constraints: const BoxConstraints(minWidth: 34),
                        height: 28,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.ink),
                        ),
                        child: Text(
                          item.size,
                          style: AppTheme.label(
                            size: 11,
                            weight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    formatPrice(item.price),
                    style: AppTheme.label(
                      size: 14,
                      weight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IconButton(
                tooltip: 'Retirer du panier',
                icon: const Icon(Icons.close, size: 20),
                onPressed: onRemove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panier vide : grande photo animée et message, comme une bannière.
class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        KenBurnsImage(
          unsplashPhoto(heroPhotos[Genders.women]![1], width: 1200),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x22000000), Color(0xCC000000)],
            ),
          ),
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 36,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children:
                [
                      Text(
                        'VOTRE PANIER',
                        style: AppTheme.label(
                          size: 11,
                          color: Colors.white70,
                          letterSpacing: 4,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Votre panier est vide',
                        style: AppTheme.display(size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Les pièces que vous ajouterez apparaîtront ici.',
                        style: AppTheme.label(
                          size: 13,
                          color: Colors.white70,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.ink,
                        ),
                        onPressed: () => context.read<HomeNavigation>().value =
                            HomeNavigation.buyTab,
                        child: const Text('DÉCOUVRIR LA COLLECTION'),
                      ),
                    ]
                    .animate(interval: 110.ms)
                    .fadeIn(duration: 700.ms)
                    .slideY(begin: 0.3, curve: Curves.easeOutCubic),
          ),
        ),
      ],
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                reached ? Icons.check : Icons.local_shipping_outlined,
                size: 16,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  reached
                      ? 'LIVRAISON À DOMICILE OFFERTE'
                      : 'PLUS QUE ${formatPrice(remaining)} POUR LA LIVRAISON OFFERTE',
                  style: AppTheme.label(
                    size: 10,
                    letterSpacing: 1.6,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween(end: (subtotal / threshold).clamp(0, 1)),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 2,
              backgroundColor: AppColors.line,
              color: AppColors.ink,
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
        border: Border(top: BorderSide(color: AppColors.ink, width: 1.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'TOTAL GÉNÉRAL',
                      style: AppTheme.label(
                        size: 12,
                        weight: FontWeight.w700,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const SizedBox(height: 2),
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
              ),
              const SizedBox(width: 12),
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
                      size: 20,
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
