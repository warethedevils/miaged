import 'package:flutter/services.dart';

/// Réseau d'une carte bancaire, déduit de ses premiers chiffres.
enum CardBrand {
  visa('Visa'),
  mastercard('Mastercard'),
  amex('American Express'),
  unknown('Carte');

  const CardBrand(this.label);
  final String label;

  static CardBrand detect(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('4')) return CardBrand.visa;
    if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(digits)) {
      return CardBrand.mastercard;
    }
    if (RegExp(r'^3[47]').hasMatch(digits)) return CardBrand.amex;
    return CardBrand.unknown;
  }
}

/// Vérifie un numéro de carte avec l'algorithme de Luhn.
bool isValidCardNumber(String number) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 13 || digits.length > 19) return false;
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var digit = int.parse(digits[digits.length - 1 - i]);
    if (i.isOdd) {
      digit *= 2;
      if (digit > 9) digit -= 9;
    }
    sum += digit;
  }
  return sum % 10 == 0;
}

/// Vérifie une date d'expiration `MM/AA` (non dépassée).
bool isValidExpiry(String input, {DateTime? now}) {
  final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(input);
  if (match == null) return false;
  final month = int.parse(match.group(1)!);
  final year = 2000 + int.parse(match.group(2)!);
  if (month < 1 || month > 12) return false;
  final today = now ?? DateTime.now();
  // La carte est valable jusqu'au dernier jour du mois indiqué.
  return DateTime(year, month + 1).isAfter(DateTime(today.year, today.month));
}

/// Formate le numéro de carte par groupes de 4 chiffres pendant la saisie.
final TextInputFormatter cardNumberFormatter = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
  if (digits.length > 19) return oldValue;
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && i % 4 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  final text = buffer.toString();
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
});

/// Formate la date d'expiration en `MM/AA` pendant la saisie.
final TextInputFormatter expiryFormatter = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
  if (digits.length > 4) return oldValue;
  final text = digits.length > 2
      ? '${digits.substring(0, 2)}/${digits.substring(2)}'
      : digits;
  return TextEditingValue(
    text: text,
    selection: TextSelection.collapsed(offset: text.length),
  );
});
