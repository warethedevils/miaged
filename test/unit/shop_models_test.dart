import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/data/seed_data.dart';
import 'package:miaged/models/clothing.dart';
import 'package:miaged/models/order.dart';
import 'package:miaged/utils/payment_validation.dart';

void main() {
  group('Clothing', () {
    const sale = Clothing(
      id: 'x',
      title: 'Robe',
      category: 'Robe',
      size: 'S–L',
      brand: 'B',
      price: 70,
      oldPrice: 100,
      sizes: ['S', 'M', 'L'],
      image: '',
    );

    test('calcule la réduction des articles soldés', () {
      expect(sale.isOnSale, isTrue);
      expect(sale.discountPercent, 30);
    });

    test('un article sans ancien prix n\'est pas soldé', () {
      const regular = Clothing(
        id: 'y',
        title: 'T-shirt',
        category: 'Haut',
        size: 'M',
        brand: 'B',
        price: 10,
        image: '',
      );
      expect(regular.isOnSale, isFalse);
      expect(regular.availableSizes, ['M']);
    });

    test('la galerie ajoute des plans rapprochés aux photos Unsplash', () {
      expect(seedClothes.first.gallery, hasLength(3));
      expect(sale.gallery, hasLength(1));
    });

    test('toMap / fromMap conservent rayon, tailles et soldes', () {
      final copy = Clothing.fromMap('x', sale.toMap()..remove('createdAt'));
      expect(copy.sizes, ['S', 'M', 'L']);
      expect(copy.oldPrice, 100);
      expect(copy.gender, Genders.women);
    });

    test('le catalogue contient les deux rayons et des soldes', () {
      expect(seedClothes.where((c) => c.gender == Genders.women), isNotEmpty);
      expect(seedClothes.where((c) => c.gender == Genders.men), isNotEmpty);
      expect(seedClothes.where((c) => c.isOnSale), isNotEmpty);
    });
  });

  group('livraison', () {
    test('la livraison à domicile est offerte dès 50 €', () {
      expect(DeliveryMethod.home.costFor(30), 3.95);
      expect(DeliveryMethod.home.costFor(50), 0);
      expect(DeliveryMethod.store.costFor(10), 0);
      expect(DeliveryMethod.relay.costFor(80), 2.95);
    });
  });

  group('validation des cartes', () {
    test('algorithme de Luhn', () {
      expect(isValidCardNumber('4242 4242 4242 4242'), isTrue);
      expect(isValidCardNumber('4242 4242 4242 4241'), isFalse);
      expect(isValidCardNumber('1234'), isFalse);
    });

    test('détection du réseau', () {
      expect(CardBrand.detect('4111'), CardBrand.visa);
      expect(CardBrand.detect('5555'), CardBrand.mastercard);
      expect(CardBrand.detect('3782'), CardBrand.amex);
      expect(CardBrand.detect('9999'), CardBrand.unknown);
    });

    test('date d\'expiration', () {
      final now = DateTime(2026, 12, 2);
      expect(isValidExpiry('12/26', now: now), isTrue);
      expect(isValidExpiry('11/26', now: now), isFalse);
      expect(isValidExpiry('13/30', now: now), isFalse);
      expect(isValidExpiry('1230', now: now), isFalse);
    });

    test('mise en forme pendant la saisie', () {
      String format(TextInputFormatter f, String text) => f
          .formatEditUpdate(
            TextEditingValue.empty,
            TextEditingValue(text: text),
          )
          .text;
      expect(
        format(cardNumberFormatter, '4242424242424242'),
        '4242 4242 4242 4242',
      );
      expect(format(expiryFormatter, '1229'), '12/29');
    });
  });
}
