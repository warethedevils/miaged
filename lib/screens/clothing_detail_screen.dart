import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../repositories/cart_repository.dart';
import '../state/session_controller.dart';
import '../utils/formatters.dart';
import '../widgets/clothing_image.dart';

/// US#3 : détail d'un vêtement.
class ClothingDetailScreen extends StatefulWidget {
  const ClothingDetailScreen({super.key, required this.clothing});

  final Clothing clothing;

  @override
  State<ClothingDetailScreen> createState() => _ClothingDetailScreenState();
}

class _ClothingDetailScreenState extends State<ClothingDetailScreen> {
  bool _adding = false;

  Future<void> _addToCart() async {
    final user = context.read<SessionController>().user;
    if (user == null || _adding) return;
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _adding = true);
    try {
      await context.read<CartRepository>().add(user.id, widget.clothing);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('« ${widget.clothing.title} » ajouté au panier'),
          ),
        );
    } catch (error) {
      debugPrint('[MIAGED] Ajout au panier impossible : $error');
      messenger.showSnackBar(
        const SnackBar(content: Text('Ajout au panier impossible, réessayez.')),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clothing = widget.clothing;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AspectRatio(
                aspectRatio: 4 / 5,
                child: Hero(
                  tag: 'clothing-${clothing.id}',
                  child: ClothingImage(
                    clothing.image,
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                clothing.brand.toUpperCase(),
                style: textTheme.labelLarge?.copyWith(
                  letterSpacing: 1.5,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                clothing.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatPrice(clothing.price),
                style: textTheme.headlineSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.category_outlined,
                      label: 'Catégorie',
                      value: clothing.category,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.straighten,
                      label: 'Taille',
                      value: clothing.size,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.sell_outlined,
                      label: 'Marque',
                      value: clothing.brand,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Boutons toujours visibles en bas de l'écran (les messages
      // de confirmation s'affichent au-dessus sans les masquer).
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Retour'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _adding ? null : _addToCart,
                      icon: _adding
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.add_shopping_cart),
                      label: const Text('Ajouter au panier'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label, style: const TextStyle(color: Colors.black54)),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    );
  }
}
