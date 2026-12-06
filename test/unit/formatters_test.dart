import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/utils/formatters.dart';

void main() {
  group('formatPrice', () {
    test('formate à la française avec deux décimales', () {
      expect(formatPrice(14.9), '14,90 €');
      expect(formatPrice(0), '0,00 €');
    });

    test('sépare les milliers', () {
      expect(formatPrice(1234.5), '1 234,50 €');
    });
  });

  group('parsePrice', () {
    test('accepte la virgule et le point', () {
      expect(parsePrice('12,5'), 12.5);
      expect(parsePrice('12.50'), 12.5);
      expect(parsePrice(' 30 '), 30);
    });

    test('refuse un texte invalide', () {
      expect(parsePrice(''), isNull);
      expect(parsePrice('abc'), isNull);
    });
  });

  group('dates', () {
    test('formatDate produit jj/mm/aaaa', () {
      expect(formatDate(DateTime(1993, 12, 2)), '02/12/1993');
    });

    test('parseDate lit une date valide et rejette une date impossible', () {
      expect(parseDate('12/12/1993'), DateTime(1993, 12, 12));
      expect(parseDate('31/02/2020'), isNull);
      expect(parseDate('hier'), isNull);
    });
  });

  group('priceInputFormatter', () {
    TextEditingValue apply(String oldText, String newText) =>
        priceInputFormatter.formatEditUpdate(
          TextEditingValue(text: oldText),
          TextEditingValue(text: newText),
        );

    test('accepte les chiffres et deux décimales', () {
      expect(apply('12', '12,5').text, '12,5');
      expect(apply('12,5', '12,50').text, '12,50');
    });

    test('refuse les lettres et une troisième décimale', () {
      expect(apply('12', '12a').text, '12');
      expect(apply('12,50', '12,505').text, '12,50');
    });
  });
}
