import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../repositories/order_repository.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/payment_validation.dart';
import '../utils/routes.dart';
import '../widgets/clothing_image.dart';
import '../widgets/payment_widgets.dart';
import 'order_confirmation_screen.dart';

/// Magasins proposés pour le retrait.
const List<(String, String)> pickupStores = [
  (
    'MIAGED Casablanca – Morocco Mall',
    'Boulevard de l\'Océan, 20180 Casablanca',
  ),
  ('MIAGED Rabat – Arribat Center', 'Avenue Mohammed VI, 10100 Rabat'),
  ('MIAGED Marrakech – Menara Mall', 'Avenue Mohammed VI, 40000 Marrakech'),
  (
    'MIAGED Nice – Cap 3000',
    'Avenue Eugène Donadeï, 06700 Saint-Laurent-du-Var',
  ),
  ('MIAGED Paris – Rivoli', '112 rue de Rivoli, 75001 Paris'),
];

/// Points relais proposés.
const List<(String, String)> relayPoints = [
  ('Relais Tabac Presse du Centre', 'Ouvert du lundi au samedi, 8h – 20h'),
  ('Épicerie du Marché', 'Ouvert 7j/7, 9h – 21h'),
  ('Pressing Les Arcades', 'Ouvert du mardi au samedi, 9h – 19h'),
];

/// Tunnel de commande : livraison puis paiement (paiement simulé).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.items});

  final List<CartItem> items;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;

  DeliveryMethod _delivery = DeliveryMethod.home;
  int _store = 0;
  int _relay = 0;
  final _deliveryForm = GlobalKey<FormState>();
  late final _address = TextEditingController();
  late final _postalCode = TextEditingController();
  late final _city = TextEditingController();

  PaymentMethod _payment = PaymentMethod.card;
  final _paymentForm = GlobalKey<FormState>();
  final _cardNumber = TextEditingController();
  final _cardHolder = TextEditingController();
  final _cardExpiry = TextEditingController();
  final _cardCvv = TextEditingController();
  final _cvvFocus = FocusNode();
  final _giftCode = TextEditingController();
  bool _processing = false;

  double get _subtotal => cartTotal(widget.items);
  double get _shipping => _delivery.costFor(_subtotal);

  @override
  void initState() {
    super.initState();
    final user = context.read<SessionController>().user;
    _address.text = user?.address ?? '';
    _postalCode.text = user?.postalCode ?? '';
    _city.text = user?.city ?? '';
    for (final c in [_cardNumber, _cardHolder, _cardExpiry, _cardCvv]) {
      c.addListener(() => setState(() {}));
    }
    _cvvFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [
      _address,
      _postalCode,
      _city,
      _cardNumber,
      _cardHolder,
      _cardExpiry,
      _cardCvv,
      _giftCode,
    ]) {
      c.dispose();
    }
    _cvvFocus.dispose();
    super.dispose();
  }

  String get _deliveryAddress => switch (_delivery) {
    DeliveryMethod.home =>
      '${_address.text.trim()}, ${_postalCode.text.trim()} ${_city.text.trim()}',
    DeliveryMethod.store =>
      '${pickupStores[_store].$1} — ${pickupStores[_store].$2}',
    DeliveryMethod.relay => relayPoints[_relay].$1,
  };

  void _next() {
    if (_delivery == DeliveryMethod.home &&
        !_deliveryForm.currentState!.validate()) {
      return;
    }
    if (_payment == PaymentMethod.cashOnDelivery &&
        _delivery != DeliveryMethod.home) {
      _payment = PaymentMethod.card;
    }
    setState(() => _step = 1);
  }

  Future<void> _pay() async {
    if (_processing) return;
    if (!(_paymentForm.currentState?.validate() ?? true)) return;
    final user = context.read<SessionController>().user;
    if (user == null) return;

    final paymentDetail = switch (_payment) {
      PaymentMethod.card => () {
        final digits = _cardNumber.text.replaceAll(' ', '');
        return '${CardBrand.detect(digits).label} •••• ${digits.substring(digits.length - 4)}';
      }(),
      PaymentMethod.giftCard =>
        'Carte cadeau •••• ${_giftCode.text.trim().substring(_giftCode.text.trim().length - 4)}',
      _ => _payment.label,
    };

    setState(() => _processing = true);
    final orders = context.read<OrderRepository>();
    final navigator = Navigator.of(context);
    try {
      // Simulation du dialogue avec la banque.
      await Future<void>.delayed(const Duration(milliseconds: 1800));
      final order = await orders.place(
        user.id,
        ShopOrder(
          id: '',
          items: widget.items,
          delivery: _delivery,
          deliveryAddress: _deliveryAddress,
          payment: _payment,
          paymentDetail: paymentDetail,
          subtotal: _subtotal,
          shipping: _shipping,
        ),
      );
      navigator.pushReplacement(
        fadeRoute(OrderConfirmationScreen(order: order)),
      );
    } catch (error) {
      debugPrint('[MIAGED] Commande impossible : $error');
      if (mounted) {
        setState(() => _processing = false);
        showMessage(context, 'Paiement refusé, réessayez.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0 && !_processing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_processing) setState(() => _step = 0);
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(title: const Text('COMMANDE')),
            body: Column(
              children: [
                _StepIndicator(step: _step),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _step == 0 ? _buildDelivery() : _buildPayment(),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _BottomBar(
              total: _subtotal + _shipping,
              label: _step == 0
                  ? 'CONTINUER'
                  : 'PAYER ${formatPrice(_subtotal + _shipping)}',
              onPressed: _step == 0 ? _next : _pay,
            ),
          ),
          if (_processing) const _ProcessingOverlay(),
        ],
      ),
    );
  }

  // ───────────────────────── Étape 1 : livraison ─────────────────────────

  Widget _buildDelivery() {
    return ListView(
      key: const ValueKey('delivery'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _Title('OÙ VOULEZ-VOUS RECEVOIR VOTRE COMMANDE ?'),
        for (final method in DeliveryMethod.values) ...[
          _OptionTile(
            selected: _delivery == method,
            onTap: () => setState(() => _delivery = method),
            icon: switch (method) {
              DeliveryMethod.home => Icons.home_outlined,
              DeliveryMethod.store => Icons.storefront_outlined,
              DeliveryMethod.relay => Icons.inventory_2_outlined,
            },
            title: method.label,
            subtitle: method.freeFrom != null
                ? '${method.description} · offerte dès ${formatPrice(method.freeFrom!)}'
                : method.description,
            trailing: Text(
              method.costFor(_subtotal) == 0
                  ? 'GRATUIT'
                  : formatPrice(method.costFor(_subtotal)),
              style: AppTheme.label(
                size: 12,
                weight: FontWeight.w700,
                color: method.costFor(_subtotal) == 0
                    ? const Color(0xFF1F7A4D)
                    : AppColors.ink,
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: _delivery == method
                ? _deliveryDetails(method)
                : const SizedBox(width: double.infinity),
          ),
        ],
        const SizedBox(height: 20),
        _OrderSummary(
          items: widget.items,
          subtotal: _subtotal,
          shipping: _shipping,
        ),
      ],
    );
  }

  Widget _deliveryDetails(DeliveryMethod method) {
    final content = switch (method) {
      DeliveryMethod.home => Form(
        key: _deliveryForm,
        child: Column(
          children: [
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Adresse'),
              validator: _required,
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _postalCode,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    decoration: const InputDecoration(labelText: 'Code postal'),
                    validator: _required,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(labelText: 'Ville'),
                    validator: _required,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      DeliveryMethod.store => _ChoiceList(
        options: pickupStores,
        selected: _store,
        onSelected: (index) => setState(() => _store = index),
      ),
      DeliveryMethod.relay => _ChoiceList(
        options: relayPoints,
        selected: _relay,
        onSelected: (index) => setState(() => _relay = index),
      ),
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: content,
    );
  }

  // ───────────────────────── Étape 2 : paiement ─────────────────────────

  Widget _buildPayment() {
    final methods = PaymentMethod.values.where(
      (m) =>
          m != PaymentMethod.cashOnDelivery || _delivery == DeliveryMethod.home,
    );
    return Form(
      key: _paymentForm,
      child: ListView(
        key: const ValueKey('payment'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Title('CHOISISSEZ VOTRE MOYEN DE PAIEMENT'),
          for (final method in methods) ...[
            _OptionTile(
              selected: _payment == method,
              onTap: () => setState(() => _payment = method),
              title: method.label,
              subtitle: method.description,
              trailing: PaymentLogo(method),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              child: _payment == method
                  ? _paymentDetails(method)
                  : const SizedBox(width: double.infinity),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.lock_outline, size: 16, color: AppColors.muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Paiement sécurisé · démonstration : aucun débit réel n\'est effectué '
                  'et les données de carte ne sont jamais enregistrées.',
                  style: AppTheme.label(
                    size: 11,
                    color: AppColors.muted,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _DeliveryRecap(
            method: _delivery,
            address: _deliveryAddress,
            onEdit: () => setState(() => _step = 0),
          ),
          const SizedBox(height: 16),
          _OrderSummary(
            items: widget.items,
            subtotal: _subtotal,
            shipping: _shipping,
          ),
        ],
      ),
    );
  }

  Widget _paymentDetails(PaymentMethod method) {
    Widget info(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Text(
        text,
        style: AppTheme.label(
          size: 12,
          color: AppColors.muted,
          letterSpacing: 0.2,
        ),
      ),
    );

    switch (method) {
      case PaymentMethod.card:
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: CardPreview(
                      number: _cardNumber.text,
                      holder: _cardHolder.text,
                      expiry: _cardExpiry.text,
                      cvv: _cardCvv.text,
                      showBack: _cvvFocus.hasFocus,
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .scale(begin: const Offset(0.92, 0.92)),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('card-number'),
                controller: _cardNumber,
                keyboardType: TextInputType.number,
                inputFormatters: [cardNumberFormatter],
                decoration: const InputDecoration(
                  labelText: 'Numéro de carte',
                  hintText: '4242 4242 4242 4242',
                ),
                validator: (value) => isValidCardNumber(value ?? '')
                    ? null
                    : 'Numéro de carte invalide',
              ),
              TextFormField(
                key: const Key('card-holder'),
                controller: _cardHolder,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Titulaire de la carte',
                ),
                validator: _required,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('card-expiry'),
                      controller: _cardExpiry,
                      keyboardType: TextInputType.number,
                      inputFormatters: [expiryFormatter],
                      decoration: const InputDecoration(
                        labelText: 'Expiration',
                        hintText: 'MM/AA',
                      ),
                      validator: (value) =>
                          isValidExpiry(value ?? '') ? null : 'Date invalide',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      key: const Key('card-cvv'),
                      controller: _cardCvv,
                      focusNode: _cvvFocus,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: const InputDecoration(labelText: 'CVV'),
                      validator: (value) =>
                          RegExp(r'^\d{3,4}$').hasMatch(value ?? '')
                          ? null
                          : 'CVV invalide',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case PaymentMethod.giftCard:
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: TextFormField(
            controller: _giftCode,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(16),
            ],
            decoration: const InputDecoration(
              labelText: 'Code de la carte cadeau (16 caractères)',
            ),
            validator: (value) =>
                (value ?? '').trim().length == 16 ? null : 'Code invalide',
          ),
        );
      case PaymentMethod.paypal:
        return info(
          'Après validation, vous serez redirigé vers PayPal pour vous connecter et confirmer le paiement.',
        );
      case PaymentMethod.applePay:
        return info(
          'Confirmez le paiement avec Face ID, Touch ID ou le code de votre appareil.',
        );
      case PaymentMethod.googlePay:
        return info(
          'Payez avec une carte enregistrée dans votre compte Google.',
        );
      case PaymentMethod.cashOnDelivery:
        return info(
          'Réglez votre commande en espèces ou par carte au livreur. Frais de service : offerts.',
        );
    }
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Champ obligatoire' : null;
}

// ───────────────────────── Composants ─────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['LIVRAISON', 'PAIEMENT', 'CONFIRMATION'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            // Libellés souples : abrégés plutôt que de déborder sur petit écran.
            Flexible(
              flex: 3,
              child: Text(
                '${i + 1}  ${labels[i]}',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.label(
                  size: 10,
                  letterSpacing: 1.6,
                  weight: i == step ? FontWeight.w700 : FontWeight.w400,
                  color: i <= step ? AppColors.ink : AppColors.muted,
                ),
              ),
            ),
            if (i < labels.length - 1)
              Expanded(
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  color: AppColors.line,
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOutCubic,
                    widthFactor: i < step ? 1 : 0,
                    child: Container(color: AppColors.ink),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 14),
      child: Text(
        text,
        style: AppTheme.label(
          size: 12,
          weight: FontWeight.w700,
          letterSpacing: 2,
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.selected,
    required this.onTap,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.icon,
  });

  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.line,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.ink,
                    width: selected ? 5.5 : 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              if (icon != null) ...[
                Icon(icon, size: 22),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: AppTheme.label(
                        size: 12,
                        weight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AppTheme.label(
                        size: 11,
                        color: AppColors.muted,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceList extends StatelessWidget {
  const _ChoiceList({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, String)> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (index, option) in options.indexed)
          InkWell(
            onTap: () => onSelected(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Icon(
                    index == selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          option.$1,
                          style: AppTheme.label(
                            size: 13,
                            letterSpacing: 0.3,
                            weight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          option.$2,
                          style: AppTheme.label(
                            size: 11,
                            color: AppColors.muted,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DeliveryRecap extends StatelessWidget {
  const _DeliveryRecap({
    required this.method,
    required this.address,
    required this.onEdit,
  });

  final DeliveryMethod method;
  final String address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      color: AppColors.mist,
      child: Row(
        children: [
          const Icon(Icons.local_shipping_outlined, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  method.label.toUpperCase(),
                  style: AppTheme.label(
                    size: 11,
                    weight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  address,
                  style: AppTheme.label(size: 12, letterSpacing: 0.2),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onEdit, child: const Text('MODIFIER')),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.items,
    required this.subtotal,
    required this.shipping,
  });

  final List<CartItem> items;
  final double subtotal;
  final double shipping;

  @override
  Widget build(BuildContext context) {
    Widget line(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: AppTheme.label(
              size: 12,
              letterSpacing: 0.6,
              weight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTheme.label(
              size: bold ? 15 : 12,
              letterSpacing: 0.4,
              weight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(border: Border.all(color: AppColors.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RÉCAPITULATIF (${items.length})',
            style: AppTheme.label(
              size: 11,
              weight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) =>
                  SizedBox(width: 64, child: ClothingImage(items[index].image)),
            ),
          ),
          const SizedBox(height: 12),
          line('Sous-total', formatPrice(subtotal)),
          line('Livraison', shipping == 0 ? 'Gratuite' : formatPrice(shipping)),
          const Divider(height: 18),
          line('TOTAL', formatPrice(subtotal + shipping), bold: true),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.total,
    required this.label,
    required this.onPressed,
  });

  final double total;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: FilledButton(
            key: const Key('checkout-next'),
            onPressed: onPressed,
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

class _ProcessingOverlay extends StatelessWidget {
  const _ProcessingOverlay();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ColoredBox(
        color: Colors.white.withValues(alpha: 0.94),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 46,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'PAIEMENT EN COURS',
                style: AppTheme.label(
                  size: 12,
                  weight: FontWeight.w700,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Connexion sécurisée avec votre banque…',
                style: AppTheme.label(
                  size: 12,
                  color: AppColors.muted,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ).animate().fadeIn(duration: 300.ms),
        ),
      ),
    );
  }
}
