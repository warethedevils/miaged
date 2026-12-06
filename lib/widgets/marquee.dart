import 'package:material_ui/material_ui.dart';

/// Bandeau de texte qui défile en continu (annonces, soldes…).
class Marquee extends StatefulWidget {
  const Marquee({
    super.key,
    required this.text,
    required this.style,
    this.background = Colors.black,
    this.height = 34,
    this.pixelsPerSecond = 40,
  });

  final String text;
  final TextStyle style;
  final Color background;
  final double height;
  final double pixelsPerSecond;

  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  double _segmentWidth = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start(double segmentWidth) {
    if (segmentWidth == _segmentWidth) return;
    _segmentWidth = segmentWidth;
    _controller
      ..duration = Duration(
        milliseconds: (segmentWidth / widget.pixelsPerSecond * 1000).round(),
      )
      ..repeat();
  }

  @override
  Widget build(BuildContext context) {
    final segment = '${widget.text}     •     ';
    final painter = TextPainter(
      text: TextSpan(text: segment, style: widget.style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final segmentWidth = painter.width;
    painter.dispose();

    if (!MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _start(segmentWidth);
      });
    }

    return Container(
      height: widget.height,
      color: widget.background,
      alignment: Alignment.centerLeft,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final copies = (constraints.maxWidth / segmentWidth).ceil() + 2;
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => Transform.translate(
                offset: Offset(-_controller.value * segmentWidth, 0),
                child: child,
              ),
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                maxWidth: double.infinity,
                child: Text(
                  List.filled(copies, segment).join(),
                  maxLines: 1,
                  softWrap: false,
                  style: widget.style,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
