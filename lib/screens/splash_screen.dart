import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/miaged_logo.dart';
import 'login_screen.dart';

/// Écran d'ouverture, mis en scène comme celui des applications mobiles
/// grand public (type Tinder) : fond plein écran, emblème blanc qui surgit
/// au centre, nom de la marque qui se déploie à côté, puis un « battement de
/// cœur » avant d'entrer dans l'application.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Noir encre de la charte MIAGED, légèrement réchauffé en diagonale.
  static const gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.ink, Color(0xFF1C1A18), Color(0xFF2A2623)],
  );

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    _controller
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _openLogin();
      })
      ..forward();
  }

  void _openLogin() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 700),
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween(begin: 1.06, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Avancement (0 → 1) de l'animation entre [begin] et [end].
  double _phase(double begin, double end, [Curve curve = Curves.linear]) {
    final t = ((_controller.value - begin) / (end - begin)).clamp(0.0, 1.0);
    return curve.transform(t);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: SplashScreen.gradient),
          child: SizedBox.expand(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                // 1. L'emblème surgit avec un rebond.
                final pop = _phase(0.0, 0.22, Curves.easeOutBack);
                // 2. Il se balance comme un cintre qu'on vient d'accrocher.
                final swingT = _phase(0.12, 0.5);
                final swing =
                    math.sin(swingT * math.pi * 3) * 0.22 * (1 - swingT);
                // 3. Le nom se déploie à droite de l'emblème.
                final reveal = _phase(0.3, 0.55, Curves.easeOutCubic);
                // 4. Deux battements de cœur.
                final beat = _phase(0.58, 0.9);
                final pulse =
                    1 +
                    0.07 *
                        math.sin(beat * math.pi * 2).abs() *
                        (1 - beat * 0.4);
                final tagline = _phase(0.62, 0.82, Curves.easeOut);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ondes blanches émises au moment des battements.
                    for (final delay in const [0.58, 0.72])
                      _Ripple(progress: _phase(delay, delay + 0.28)),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.scale(
                          scale: pulse,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Opacity(
                                opacity: pop.clamp(0.0, 1.0),
                                child: Transform.scale(
                                  scale: pop,
                                  child: Transform.rotate(
                                    angle: swing,
                                    alignment: const Alignment(0, -0.6),
                                    child: const MiagedEmblem(size: 76),
                                  ),
                                ),
                              ),
                              ClipRect(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: reveal,
                                  child: Opacity(
                                    opacity: reveal,
                                    child: Padding(
                                      padding: const EdgeInsets.only(left: 12),
                                      child: Text(
                                        'miaged',
                                        style: AppTheme.label(
                                          size: 52,
                                          weight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: -1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Opacity(
                          opacity: tagline,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - tagline)),
                            child: Text(
                              'MAISON DE MODE',
                              style: AppTheme.label(
                                size: 11,
                                weight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.85),
                                letterSpacing: 6,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Ripple extends StatelessWidget {
  const _Ripple({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    if (progress == 0 || progress == 1) return const SizedBox.shrink();
    final size = 90 + 420 * Curves.easeOut.transform(progress);
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.10 * (1 - progress)),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45 * (1 - progress)),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
