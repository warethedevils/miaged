import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

/// Affiche l'image d'un vêtement, qu'elle soit une URL ou un data URI base64.
class ClothingImage extends StatelessWidget {
  const ClothingImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  final String source;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: const Color(0xFFF1ECE8),
        child: SizedBox.expand(child: _buildImage()),
      ),
    );
  }

  Widget _buildImage() {
    final bytes = decodeDataUri(source);
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => const _Placeholder(),
      );
    }
    if (source.startsWith('http')) {
      return Image.network(
        source,
        fit: fit,
        // Sur le web, repli sur une balise <img> si le serveur refuse le CORS.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorBuilder: (_, _, _) => const _Placeholder(),
      );
    }
    return const _Placeholder();
  }
}

/// Décode une image `data:image/...;base64,...`, `null` si ce n'en est pas une.
Uint8List? decodeDataUri(String source) {
  if (!source.startsWith('data:')) return null;
  final comma = source.indexOf(',');
  if (comma == -1) return null;
  try {
    return base64Decode(source.substring(comma + 1));
  } on FormatException {
    return null;
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.checkroom_outlined, size: 40, color: Colors.black26),
    );
  }
}
