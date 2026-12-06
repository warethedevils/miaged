import 'package:material_ui/material_ui.dart';

import '../models/clothing.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Prix d'un vêtement ; pour un article soldé : ancien prix barré,
/// nouveau prix en rouge et pourcentage de réduction.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.clothing, this.size = 12});

  final Clothing clothing;
  final double size;

  @override
  Widget build(BuildContext context) {
    final price = Text(
      formatPrice(clothing.price),
      style: AppTheme.label(
        size: size,
        weight: FontWeight.w600,
        letterSpacing: 0.6,
        color: clothing.isOnSale ? AppColors.sale : AppColors.ink,
      ),
    );
    if (!clothing.isOnSale) return price;

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatPrice(clothing.oldPrice!),
          style: AppTheme.label(
            size: size,
            color: AppColors.muted,
            letterSpacing: 0.6,
          ).copyWith(decoration: TextDecoration.lineThrough),
        ),
        price,
        Text(
          '-${clothing.discountPercent}%',
          style: AppTheme.label(
            size: size,
            weight: FontWeight.w700,
            color: AppColors.sale,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
