import 'dart:math' as math;

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/order.dart';
import '../state/home_navigation.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'home_screen.dart';

/// Confirmation de commande avec coche animée.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key, required this.order});

  final ShopOrder order;

  @override
  Widget build(BuildContext context) {
    final eta = DateTime.now().add(
      Duration(days: order.delivery == DeliveryMethod.relay ? 5 : 3),
    );
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: AppTheme.label(
                size: 11,
                color: AppColors.muted,
                letterSpacing: 1.4,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.label(size: 13, letterSpacing: 0.2),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 48, 28, 28),
              children: [
                const Center(child: _AnimatedCheck()),
                const SizedBox(height: 28),
                ...[
                      Text(
                        'Merci pour\nvotre commande',
                        textAlign: TextAlign.center,
                        style: AppTheme.display(
                          size: 36,
                          style: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'COMMANDE ${order.reference}',
                        textAlign: TextAlign.center,
                        style: AppTheme.label(
                          size: 12,
                          weight: FontWeight.w700,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Retrouvez-la à tout moment dans votre profil, rubrique « Mes commandes ».',
                        textAlign: TextAlign.center,
                        style: AppTheme.label(
                          size: 12,
                          color: AppColors.muted,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Divider(),
                      row('LIVRAISON', order.delivery.label),
                      row('ADRESSE', order.deliveryAddress),
                      row('ESTIMATION', 'Le ${formatDate(eta)}'),
                      row('PAIEMENT', order.paymentDetail),
                      row('ARTICLES', '${order.items.length}'),
                      row('TOTAL', formatPrice(order.total)),
                      const Divider(),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: () =>
                            HomeScreen.openTab(context, HomeNavigation.buyTab),
                        child: const Text('CONTINUER MES ACHATS'),
                      ),
                    ]
                    .animate(interval: 70.ms, delay: 900.ms)
                    .fadeIn(duration: 450.ms)
                    .slideY(begin: 0.2, curve: Curves.easeOutCubic),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedCheck extends StatelessWidget {
  const _AnimatedCheck();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeInOutCubic,
          builder: (context, value, _) => SizedBox.square(
            dimension: 96,
            child: CustomPaint(painter: _CheckPainter(value)),
          ),
        )
        .animate(delay: 1000.ms)
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.08, 1.08),
          duration: 180.ms,
        )
        .then()
        .scale(
          begin: const Offset(1.08, 1.08),
          end: const Offset(1, 1),
          duration: 220.ms,
        );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final circle = (progress / 0.6).clamp(0.0, 1.0);
    canvas.drawArc(
      Offset.zero & size,
      -math.pi / 2,
      2 * math.pi * circle,
      false,
      paint,
    );

    final check = ((progress - 0.55) / 0.45).clamp(0.0, 1.0);
    if (check == 0) return;
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.37);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * check),
      paint..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) => old.progress != progress;
}
