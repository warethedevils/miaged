import 'package:flutter/services.dart';

/// Formate un prix à la française : `1 234,50 €`.
String formatPrice(double price) {
  final fixed = price.toStringAsFixed(2);
  final parts = fixed.split('.');
  final integer = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  return '$integer,${parts[1]} €';
}

/// Lit un prix saisi par l'utilisateur (`12`, `12,5` ou `12.50`).
double? parsePrice(String input) =>
    double.tryParse(input.trim().replaceAll(',', '.'));

/// Formate une date au format `jj/mm/aaaa`.
String formatDate(DateTime date) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year}';
}

/// Lit une date au format `jj/mm/aaaa`, `null` si le texte est invalide.
DateTime? parseDate(String input) {
  final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$')
      .firstMatch(input.trim());
  if (match == null) return null;
  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);
  final date = DateTime(year, month, day);
  // Rejette les dates impossibles comme le 31/02.
  if (date.day != day || date.month != month) return null;
  return date;
}

/// N'autorise que des chiffres avec au plus un séparateur décimal
/// et deux décimales (saisie d'un prix).
final TextInputFormatter priceInputFormatter = TextInputFormatter.withFunction((
  oldValue,
  newValue,
) {
  final isValid = RegExp(r'^\d{0,6}([.,]\d{0,2})?$').hasMatch(newValue.text);
  return isValid ? newValue : oldValue;
});
