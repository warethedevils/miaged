import 'package:material_ui/material_ui.dart';

import '../models/clothing.dart';
import '../theme/app_theme.dart';
import 'clothing_image.dart';
import 'price_tag.dart';

/// Vignette produit façon catalogue de mode : grande photo sans cadre,
/// nom en majuscules, tailles et prix. La photo zoome au survol (web).
class ProductTile extends StatefulWidget {
  const ProductTile({super.key, required this.clothing, required this.onTap});

  final Clothing clothing;
  final VoidCallback onTap;

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final clothing = widget.clothing;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // La photo prend toute la hauteur laissée par les textes :
            // la vignette ne déborde jamais, quelle que soit la police.
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'clothing-${clothing.id}',
                    child: ClipRect(
                      child: AnimatedScale(
                        scale: _hovered ? 1.06 : 1,
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        child: ClothingImage(clothing.image),
                      ),
                    ),
                  ),
                  if (clothing.isOnSale)
                    Positioned(
                      left: 0,
                      top: 10,
                      child: Container(
                        color: AppColors.sale,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          '-${clothing.discountPercent}%',
                          style: AppTheme.label(
                            size: 10,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              clothing.title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(size: 11, letterSpacing: 0.8),
            ),
            const SizedBox(height: 3),
            Text(
              'Taille ${clothing.availableSizes.join(' · ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(
                size: 10,
                color: AppColors.muted,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 3),
            PriceTag(clothing: clothing, size: 11),
          ],
        ),
      ),
    );
  }
}
