import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Affiche l'image d'un vêtement, qu'elle soit une URL ou un data URI base64,
/// avec un fondu à l'apparition.
class ClothingImage extends StatelessWidget {
  const ClothingImage(
    this.source, {
    super.key,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    this.alignment = Alignment.center,
  });

  final String source;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.mist,
        child: SizedBox.expand(child: _buildImage()),
      ),
    );
  }

  Widget _fadeIn(BuildContext context, Widget child, int? frame, bool sync) {
    if (sync) return child;
    return AnimatedOpacity(
      opacity: frame == null ? 0 : 1,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      child: child,
    );
  }

  Widget _buildImage() {
    final bytes = decodeDataUri(source);
    if (bytes != null) {
      return Image.memory(
        bytes,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        frameBuilder: _fadeIn,
        errorBuilder: (_, _, _) => const _Placeholder(),
      );
    }
    if (source.startsWith('http')) {
      return Image.network(
        source,
        fit: fit,
        alignment: alignment,
        // Sur le web, repli sur une balise <img> si le serveur refuse le CORS.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        frameBuilder: _fadeIn,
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
      child: Icon(Icons.checkroom_outlined, size: 36, color: Colors.black26),
    );
  }
}
