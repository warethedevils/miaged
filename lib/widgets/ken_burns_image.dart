import 'package:material_ui/material_ui.dart';

import 'clothing_image.dart';

/// Image qui zoome et glisse lentement en boucle (effet « Ken Burns »),
/// pour donner vie aux bannières et à l'écran de connexion.
class KenBurnsImage extends StatefulWidget {
  const KenBurnsImage(
    this.source, {
    super.key,
    this.duration = const Duration(seconds: 14),
    this.maxScale = 1.18,
    this.reverse = false,
  });

  final String source;
  final Duration duration;
  final double maxScale;

  /// Inverse le sens du déplacement (pour varier d'une image à l'autre).
  final bool reverse;

  @override
  State<KenBurnsImage> createState() => _KenBurnsImageState();
}

class _KenBurnsImageState extends State<KenBurnsImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = ClothingImage(widget.source);
    // Pas d'animation infinie quand l'utilisateur demande moins d'effets.
    if (MediaQuery.disableAnimationsOf(context)) return image;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        child: image,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          final direction = widget.reverse ? -1 : 1;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..translateByDouble(
                direction * (t - 0.5) * 24,
                (t - 0.5) * 14,
                0,
                1,
              )
              ..scaleByDouble(
                1 + (widget.maxScale - 1) * t,
                1 + (widget.maxScale - 1) * t,
                1,
                1,
              ),
            child: child,
          );
        },
      ),
    );
  }
}
