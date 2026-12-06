import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_item.dart';

/// Mode de livraison choisi au moment de la commande.
enum DeliveryMethod {
  home(
    label: 'À domicile',
    description: 'Livraison en 2 à 4 jours ouvrés',
    price: 3.95,
    freeFrom: 50,
  ),
  store(
    label: 'Retrait en magasin',
    description: 'Disponible sous 2 à 3 jours',
    price: 0,
  ),
  relay(
    label: 'Point relais',
    description: 'Livraison en 3 à 5 jours ouvrés',
    price: 2.95,
  );

  const DeliveryMethod({
    required this.label,
    required this.description,
    required this.price,
    this.freeFrom,
  });

  final String label;
  final String description;
  final double price;

  /// Montant de commande à partir duquel la livraison est offerte.
  final double? freeFrom;

  double costFor(double subtotal) =>
      freeFrom != null && subtotal >= freeFrom! ? 0 : price;
}

/// Moyens de paiement proposés (paiement simulé : aucun débit réel).
enum PaymentMethod {
  card('Carte bancaire', 'Visa, Mastercard, American Express'),
  paypal('PayPal', 'Vous serez redirigé vers PayPal'),
  applePay('Apple Pay', 'Paiement rapide et sécurisé'),
  googlePay('Google Pay', 'Paiement rapide et sécurisé'),
  giftCard('Carte cadeau', 'Saisissez le code de votre carte'),
  cashOnDelivery(
    'Paiement à la livraison',
    'Uniquement pour la livraison à domicile',
  );

  const PaymentMethod(this.label, this.description);

  final String label;
  final String description;
}

/// Commande validée, stockée dans `users/{login}/orders/{id}`.
///
/// Par sécurité, seules la marque et les 4 derniers chiffres de la carte
/// sont conservés : jamais le numéro complet ni le cryptogramme.
class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.items,
    required this.delivery,
    required this.deliveryAddress,
    required this.payment,
    required this.subtotal,
    required this.shipping,
    this.paymentDetail = '',
    this.createdAt,
  });

  final String id;
  final List<CartItem> items;
  final DeliveryMethod delivery;

  /// Adresse de livraison, magasin ou point relais choisi.
  final String deliveryAddress;
  final PaymentMethod payment;

  /// Ex : « Visa •••• 4242 ».
  final String paymentDetail;
  final double subtotal;
  final double shipping;
  final DateTime? createdAt;

  double get total => subtotal + shipping;

  /// Numéro de commande lisible (ex : MG-4F8A2C).
  String get reference =>
      'MG-${(id.length >= 6 ? id.substring(0, 6) : id).toUpperCase()}';

  Map<String, dynamic> toMap() => {
    'items': [
      for (final item in items)
        {
          'clothingId': item.clothingId,
          'title': item.title,
          'size': item.size,
          'price': item.price,
          'image': item.image,
          'brand': item.brand,
        },
    ],
    'delivery': delivery.name,
    'deliveryAddress': deliveryAddress,
    'payment': payment.name,
    'paymentDetail': paymentDetail,
    'subtotal': subtotal,
    'shipping': shipping,
    'total': total,
    'createdAt': FieldValue.serverTimestamp(),
  };

  factory ShopOrder.fromMap(String id, Map<String, dynamic> data) {
    final createdAt = data['createdAt'];
    return ShopOrder(
      id: id,
      items: [
        for (final (index, item)
            in ((data['items'] as List<dynamic>?) ?? const [])
                .whereType<Map<String, dynamic>>()
                .indexed)
          CartItem.fromMap('$id-$index', item),
      ],
      delivery:
          DeliveryMethod.values.asNameMap()[data['delivery']] ??
          DeliveryMethod.home,
      deliveryAddress: (data['deliveryAddress'] as String?) ?? '',
      payment:
          PaymentMethod.values.asNameMap()[data['payment']] ??
          PaymentMethod.card,
      paymentDetail: (data['paymentDetail'] as String?) ?? '',
      subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0,
      shipping: (data['shipping'] as num?)?.toDouble() ?? 0,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
    );
  }
}
