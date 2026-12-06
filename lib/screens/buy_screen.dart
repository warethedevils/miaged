import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../repositories/clothing_repository.dart';
import '../utils/formatters.dart';
import '../widgets/clothing_image.dart';
import '../widgets/empty_state.dart';
import '../widgets/info_chip.dart';
import 'clothing_detail_screen.dart';

/// US#2 : liste des vêtements disponibles (onglet « Acheter »).
class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  late final Stream<List<Clothing>> _clothes;
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _clothes = context.read<ClothingRepository>().watchAll();
  }

  void _openDetail(Clothing clothing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClothingDetailScreen(clothing: clothing),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acheter')),
      body: StreamBuilder<List<Clothing>>(
        stream: _clothes,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              icon: Icons.cloud_off,
              title: 'Impossible de charger les vêtements',
              message: 'Vérifiez votre connexion puis réessayez.',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final clothes = snapshot.data!;
          if (clothes.isEmpty) {
            return const EmptyState(
              icon: Icons.checkroom_outlined,
              title: 'Aucun vêtement pour le moment',
            );
          }

          // Catégories présentes, dans l'ordre de référence.
          final categories = ClothingCategories.all
              .where((c) => clothes.any((clothing) => clothing.category == c))
              .toList();
          final visible = _selectedCategory == null
              ? clothes
              : clothes.where((c) => c.category == _selectedCategory).toList();

          return Column(
            children: [
              _CategoryFilter(
                categories: categories,
                selected: _selectedCategory,
                onSelected: (category) =>
                    setState(() => _selectedCategory = category),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final clothing = visible[index];
                    return ClothingCard(
                      clothing: clothing,
                      onTap: () => _openDetail(clothing),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        children: [
          for (final category in [null, ...categories])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category ?? 'Tous'),
                selected: selected == category,
                onSelected: (_) => onSelected(category),
              ),
            ),
        ],
      ),
    );
  }
}

/// Carte d'un vêtement : image, titre, taille et prix.
class ClothingCard extends StatelessWidget {
  const ClothingCard({super.key, required this.clothing, required this.onTap});

  final Clothing clothing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'clothing-${clothing.id}',
                child: ClothingImage(clothing.image),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothing.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InfoChip(label: 'Taille ${clothing.size}'),
                      const Spacer(),
                      Text(
                        formatPrice(clothing.price),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
