import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/models/clothing.dart';
import 'package:miaged/services/clothing_classifier.dart';

void main() {
  group('ClothingAnalysis.fromJson', () {
    test('lit une réponse valide de Gemini', () {
      final analysis = ClothingAnalysis.fromJson({
        'isClothing': true,
        'category': 'Pantalon',
        'suggestedTitle': ' Jean slim bleu ',
        'color': 'bleu',
      });
      expect(analysis.isClothing, isTrue);
      expect(analysis.category, 'Pantalon');
      expect(analysis.suggestedTitle, 'Jean slim bleu');
    });

    test('remplace une catégorie inconnue par la catégorie de repli', () {
      final analysis = ClothingAnalysis.fromJson({'category': 'Chaussette'});
      expect(analysis.category, ClothingCategories.fallback);
    });

    test('signale une photo sans vêtement', () {
      final analysis = ClothingAnalysis.fromJson({
        'isClothing': false,
        'category': 'Accessoire',
      });
      expect(analysis.isClothing, isFalse);
    });
  });

  group('detectImageMimeType', () {
    test('reconnaît PNG, GIF, WEBP et JPEG', () {
      expect(
        detectImageMimeType(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0])),
        'image/png',
      );
      expect(
        detectImageMimeType(Uint8List.fromList([0x47, 0x49, 0x46, 0x38])),
        'image/gif',
      );
      expect(
        detectImageMimeType(
          Uint8List.fromList('RIFF\x00\x00\x00\x00WEBPVP8 '.codeUnits),
        ),
        'image/webp',
      );
      expect(
        detectImageMimeType(Uint8List.fromList([0xFF, 0xD8, 0xFF])),
        'image/jpeg',
      );
    });
  });
}
