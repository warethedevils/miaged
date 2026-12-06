import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import '../models/clothing.dart';

/// Résultat de l'analyse d'une photo de vêtement.
class ClothingAnalysis {
  const ClothingAnalysis({
    required this.isClothing,
    required this.category,
    this.suggestedTitle = '',
    this.color = '',
  });

  /// `false` si la photo ne montre pas un vêtement.
  final bool isClothing;

  /// Une des valeurs de [ClothingCategories.all].
  final String category;

  /// Titre court proposé par l'IA (ex : "Veste en jean bleue").
  final String suggestedTitle;
  final String color;

  factory ClothingAnalysis.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as String?;
    return ClothingAnalysis(
      isClothing: (json['isClothing'] as bool?) ?? true,
      category: ClothingCategories.all.contains(category)
          ? category!
          : ClothingCategories.fallback,
      suggestedTitle: ((json['suggestedTitle'] as String?) ?? '').trim(),
      color: ((json['color'] as String?) ?? '').trim(),
    );
  }
}

/// Erreur levée quand l'analyse de l'image échoue.
class ClothingClassificationException implements Exception {
  const ClothingClassificationException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'ClothingClassificationException: $message ($cause)';
}

/// Détermine la catégorie d'un vêtement à partir de sa photo.
///
/// L'interface permet de remplacer l'implémentation (autre modèle,
/// faux classifieur dans les tests…) sans toucher aux écrans.
abstract interface class ClothingClassifier {
  Future<ClothingAnalysis> analyze(Uint8List imageBytes, String mimeType);
}

/// Implémentation basée sur Gemini via Firebase AI Logic.
///
/// Aucune clé d'API n'est embarquée dans l'application : les appels passent
/// par le projet Firebase (Gemini Developer API), protégés par App Check.
class GeminiClothingClassifier implements ClothingClassifier {
  GeminiClothingClassifier({GenerativeModel? model})
    : _model =
          model ??
          FirebaseAI.googleAI().generativeModel(
            model: modelName,
            generationConfig: GenerationConfig(
              temperature: 0,
              responseMimeType: 'application/json',
              responseSchema: _responseSchema,
            ),
          );

  /// Modèle Gemini multimodal utilisable sans facturation (plan Spark).
  static const String modelName = 'gemini-3.8-flash';

  final GenerativeModel _model;

  static final Schema _responseSchema = Schema.object(
    properties: {
      'isClothing': Schema.boolean(
        description:
            'true si la photo montre un vêtement ou un accessoire '
            'de mode porté sur le corps.',
      ),
      'category': Schema.enumString(
        enumValues: ClothingCategories.all,
        description: 'Catégorie du vêtement principal de la photo.',
      ),
      'suggestedTitle': Schema.string(
        description:
            'Titre de fiche produit court en français, '
            '2 à 5 mots, sans marque (ex : "Veste en jean délavée").',
      ),
      'color': Schema.string(
        description: 'Couleur principale du vêtement, en français.',
      ),
    },
  );

  static const String _prompt = '''
Tu es l'assistant d'une boutique de vêtements d'occasion.
Analyse la photo et identifie le vêtement principal (celui qui occupe le plus de place ou qui est mis en avant).
Choisis sa catégorie parmi :
- Haut : t-shirt, top, débardeur, polo
- Chemise : chemise, chemisier
- Pull : pull, sweat, gilet, hoodie
- Veste : veste, blouson, bomber, blazer
- Manteau : manteau, trench, doudoune, parka
- Pantalon : jean, chino, jogging, legging
- Short
- Jupe
- Robe : robe, combinaison
- Chaussures
- Accessoire : sac, ceinture, chapeau, écharpe, bijou
Si la photo ne montre aucun vêtement, mets isClothing à false.''';

  @override
  Future<ClothingAnalysis> analyze(
    Uint8List imageBytes,
    String mimeType,
  ) async {
    try {
      final response = await _model.generateContent([
        Content.multi([
          TextPart(_prompt),
          InlineDataPart(mimeType, imageBytes),
        ]),
      ]);
      final text = response.text;
      if (text == null || text.isEmpty) {
        throw const ClothingClassificationException(
          'Le modèle n\'a renvoyé aucune réponse.',
        );
      }
      developer.log('Réponse Gemini : $text', name: 'MIAGED.ai');
      return ClothingAnalysis.fromJson(
        jsonDecode(text) as Map<String, dynamic>,
      );
    } on ClothingClassificationException {
      rethrow;
    } catch (error) {
      developer.log('Échec de l\'analyse', name: 'MIAGED.ai', error: error);
      throw ClothingClassificationException(
        'Impossible d\'analyser l\'image pour le moment.',
        error,
      );
    }
  }
}

/// Devine le type MIME d'une image à partir de ses premiers octets.
String detectImageMimeType(Uint8List bytes) {
  bool startsWith(List<int> signature) =>
      bytes.length >= signature.length &&
      Iterable<int>.generate(signature.length)
          .every((i) => bytes[i] == signature[i]);

  if (startsWith(const [0x89, 0x50, 0x4E, 0x47])) return 'image/png';
  if (startsWith(const [0x47, 0x49, 0x46])) return 'image/gif';
  if (startsWith(const [0x52, 0x49, 0x46, 0x46]) &&
      bytes.length > 12 &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return 'image/webp';
  }
  return 'image/jpeg';
}
