import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'marquee.dart';

/// Bandeau promotionnel défilant, commun aux pages de la boutique.
class PromoMarquee extends StatelessWidget {
  const PromoMarquee({super.key, this.sale = false});

  /// Fond rouge (rayon Soldes) au lieu du noir.
  final bool sale;

  @override
  Widget build(BuildContext context) {
    return Marquee(
      text:
          'SOLDES JUSQU\'À -40 %     •     LIVRAISON OFFERTE DÈS 50 €     •     '
          'RETRAIT GRATUIT EN MAGASIN     •     RETOURS SOUS 30 JOURS',
      style: AppTheme.label(size: 11, color: Colors.white, letterSpacing: 2),
      background: sale ? AppColors.sale : AppColors.ink,
    );
  }
}

/// Onglet de l'en-tête (FEMME, HOMME, PANIER…) avec soulignement animé.
class HeaderTab extends StatelessWidget {
  const HeaderTab({
    super.key,
    required this.label,
    required this.selected,
    this.color = AppColors.ink,
    this.onTap,
  });

  final String label;
  final bool selected;

  /// Couleur du libellé sélectionné et du soulignement.
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: AppTheme.label(
                size: 13,
                letterSpacing: 2.6,
                weight: selected ? FontWeight.w700 : FontWeight.w400,
                color: color == AppColors.ink && !selected
                    ? AppColors.muted
                    : color,
              ),
              child: Text(label),
            ),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              height: 2,
              width: selected ? 28 : 0,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
