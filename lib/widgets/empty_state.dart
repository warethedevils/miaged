import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Message centré affiché quand une liste est vide ou en erreur.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, size: 44, color: AppColors.ink);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Légère lévitation en boucle (sauf si l'utilisateur réduit les animations).
            if (MediaQuery.disableAnimationsOf(context))
              iconWidget
            else
              iconWidget
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .moveY(
                    begin: 0,
                    end: -6,
                    duration: 1400.ms,
                    curve: Curves.easeInOut,
                  ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.display(size: 24, style: FontStyle.italic),
            ),
            if (message != null) ...[
              const SizedBox(height: 10),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTheme.label(
                  size: 13,
                  color: AppColors.muted,
                  letterSpacing: 0.2,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ).animate().fadeIn(duration: 500.ms),
      ),
    );
  }
}
