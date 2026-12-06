import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/order.dart';
import '../theme/app_theme.dart';
import '../utils/payment_validation.dart';

/// Petits logos des moyens de paiement, dessinés en code.
class PaymentLogo extends StatelessWidget {
  const PaymentLogo(this.method, {super.key});

  final PaymentMethod method;

  @override
  Widget build(BuildContext context) {
    return switch (method) {
      PaymentMethod.card => const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CardBrandBadge(CardBrand.visa),
          SizedBox(width: 4),
          CardBrandBadge(CardBrand.mastercard),
          SizedBox(width: 4),
          CardBrandBadge(CardBrand.amex),
        ],
      ),
      PaymentMethod.paypal => _Badge(
        child: RichText(
          text: TextSpan(
            style: AppTheme.label(
              size: 11,
              weight: FontWeight.w800,
              letterSpacing: 0,
            ),
            children: const [
              TextSpan(
                text: 'Pay',
                style: TextStyle(
                  color: Color(0xFF003087),
                  fontStyle: FontStyle.italic,
                ),
              ),
              TextSpan(
                text: 'Pal',
                style: TextStyle(
                  color: Color(0xFF009CDE),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
      PaymentMethod.applePay => _Badge(
        color: Colors.black,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.apple, size: 14, color: Colors.white),
            Text(
              'Pay',
              style: AppTheme.label(
                size: 11,
                weight: FontWeight.w600,
                color: Colors.white,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
      PaymentMethod.googlePay => _Badge(
        child: Text.rich(
          TextSpan(
            style: AppTheme.label(
              size: 11,
              weight: FontWeight.w600,
              letterSpacing: 0,
            ),
            children: const [
              TextSpan(
                text: 'G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: ' Pay',
                style: TextStyle(color: Color(0xFF5F6368)),
              ),
            ],
          ),
        ),
      ),
      PaymentMethod.giftCard => const _Badge(
        child: Icon(Icons.card_giftcard, size: 16),
      ),
      PaymentMethod.cashOnDelivery => const _Badge(
        child: Icon(Icons.payments_outlined, size: 16),
      ),
    };
  }
}

/// Logo d'un réseau de carte bancaire.
class CardBrandBadge extends StatelessWidget {
  const CardBrandBadge(this.brand, {super.key, this.onDark = false});

  final CardBrand brand;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    switch (brand) {
      case CardBrand.visa:
        return _Badge(
          color: onDark ? Colors.transparent : Colors.white,
          child: Text(
            'VISA',
            style: AppTheme.label(
              size: 11,
              weight: FontWeight.w900,
              letterSpacing: 0.5,
              color: onDark ? Colors.white : const Color(0xFF1A1F71),
            ).copyWith(fontStyle: FontStyle.italic),
          ),
        );
      case CardBrand.mastercard:
        return _Badge(
          color: onDark ? Colors.transparent : Colors.white,
          child: SizedBox(
            width: 26,
            height: 16,
            child: Stack(
              children: [
                Positioned(left: 2, child: _circle(const Color(0xFFEB001B))),
                Positioned(
                  left: 10,
                  child: _circle(
                    const Color(0xFFF79E1B).withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        );
      case CardBrand.amex:
        return _Badge(
          color: const Color(0xFF2E77BC),
          child: Text(
            'AMEX',
            style: AppTheme.label(
              size: 9,
              weight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        );
      case CardBrand.unknown:
        return Icon(
          Icons.credit_card,
          size: 20,
          color: onDark ? Colors.white : AppColors.ink,
        );
    }
  }

  static Widget _circle(Color color) => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Badge extends StatelessWidget {
  const _Badge({required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        border: color == Colors.white
            ? Border.all(color: AppColors.line)
            : null,
        borderRadius: BorderRadius.circular(3),
      ),
      child: child,
    );
  }
}

/// Aperçu animé de la carte bancaire : se met à jour pendant la saisie et
/// se retourne quand on saisit le cryptogramme.
class CardPreview extends StatelessWidget {
  const CardPreview({
    super.key,
    required this.number,
    required this.holder,
    required this.expiry,
    required this.cvv,
    required this.showBack,
  });

  final String number;
  final String holder;
  final String expiry;
  final String cvv;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: showBack ? 1 : 0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      builder: (context, value, _) {
        final angle = value * math.pi;
        final back = value > 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: back
              ? Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.rotationY(math.pi),
                  child: _face(_buildBack()),
                )
              : _face(_buildFront()),
        );
      },
    );
  }

  Widget _face(Widget child) {
    return AspectRatio(
      aspectRatio: 1.586,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2B2B2B), Color(0xFF0E0E0E), Color(0xFF3A2E2A)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: child,
      ),
    );
  }

  Widget _buildFront() {
    final digits = number.replaceAll(' ', '');
    final masked = StringBuffer();
    for (var i = 0; i < 16; i++) {
      if (i > 0 && i % 4 == 0) masked.write('  ');
      masked.write(i < digits.length ? digits[i] : '•');
    }
    final textStyle = AppTheme.label(
      size: 11,
      color: Colors.white70,
      letterSpacing: 1.6,
    );
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'MIAGED',
                style: AppTheme.display(
                  size: 16,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: CardBrandBadge(
                  CardBrand.detect(number),
                  key: ValueKey(CardBrand.detect(number)),
                  onDark: true,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            width: 38,
            height: 28,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              gradient: const LinearGradient(
                colors: [Color(0xFFD8B46A), Color(0xFFF2DDA4)],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            child: Text(
              masked.toString(),
              style: AppTheme.label(
                size: 19,
                color: Colors.white,
                letterSpacing: 1.5,
                weight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  holder.isEmpty ? 'NOM DU TITULAIRE' : holder.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: textStyle,
                ),
              ),
              Text(expiry.isEmpty ? 'MM/AA' : expiry, style: textStyle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        Container(height: 40, color: Colors.black),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(child: Container(height: 34, color: Colors.white24)),
              Container(
                width: 64,
                height: 34,
                color: Colors.white,
                alignment: Alignment.center,
                child: Text(
                  cvv.isEmpty ? 'CVV' : cvv,
                  style: AppTheme.label(
                    size: 14,
                    weight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
