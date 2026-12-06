import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../repositories/cart_repository.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/clothing_image.dart';
import '../widgets/price_tag.dart';
import '../state/home_navigation.dart';
import 'home_screen.dart';

/// US#3 : détail d'un vêtement, avec galerie photo et choix de la taille.
class ClothingDetailScreen extends StatefulWidget {
  const ClothingDetailScreen({super.key, required this.clothing});

  final Clothing clothing;

  @override
  State<ClothingDetailScreen> createState() => _ClothingDetailScreenState();
}

class _ClothingDetailScreenState extends State<ClothingDetailScreen> {
  final _gallery = PageController();
  int _photo = 0;
  String? _size;
  bool _adding = false;
  bool _justAdded = false;

  Clothing get _clothing => widget.clothing;

  @override
  void initState() {
    super.initState();
    // Taille unique : sélectionnée d'office.
    if (_clothing.availableSizes.length == 1) {
      _size = _clothing.availableSizes.first;
    }
  }

  @override
  void dispose() {
    _gallery.dispose();
    super.dispose();
  }

  Future<void> _addToCart() async {
    final user = context.read<SessionController>().user;
    if (user == null || _adding) return;

    // Comme sur les sites de mode : on demande la taille si besoin.
    final size = _size ?? await _askSize();
    if (size == null || !mounted) return;
    setState(() {
      _size = size;
      _adding = true;
    });

    try {
      await context.read<CartRepository>().add(user.id, _clothing, size: size);
      if (!mounted) return;
      setState(() => _justAdded = true);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '« ${_clothing.title} » (taille $size) ajouté au panier',
            ),
            // Se ferme seul malgré l'action (sinon il masquerait le panier).
            persist: false,
            duration: const Duration(seconds: 3),
            action: SnackBarAction(
              label: 'VOIR',
              textColor: Colors.white,
              onPressed: () =>
                  HomeScreen.openTab(context, HomeNavigation.cartTab),
            ),
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (mounted) setState(() => _justAdded = false);
    } catch (error) {
      debugPrint('[MIAGED] Ajout au panier impossible : $error');
      if (mounted) {
        showMessage(context, 'Ajout au panier impossible, réessayez.');
      }
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<String?> _askSize() {
    return showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SÉLECTIONNEZ UNE TAILLE',
              style: AppTheme.label(
                size: 12,
                weight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            for (final size in _clothing.availableSizes)
              ListTile(
                title: Center(
                  child: Text(
                    size,
                    style: AppTheme.label(size: 15, letterSpacing: 1),
                  ),
                ),
                onTap: () => Navigator.pop(context, size),
              ),
            TextButton(
              onPressed: () => _showSizeGuide(context),
              child: const Text('GUIDE DES TAILLES'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSizeGuide(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => const SafeArea(child: _SizeGuide()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final gallery = _Gallery(
      clothing: _clothing,
      controller: _gallery,
      page: _photo,
      onPageChanged: (page) => setState(() => _photo = page),
    );
    final info = _buildInfo(context);

    return Scaffold(
      extendBodyBehindAppBar: !wide,
      appBar: AppBar(
        backgroundColor: wide ? AppColors.paper : Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.85),
            child: BackButton(
              color: AppColors.ink,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: gallery),
                Expanded(
                  flex: 2,
                  child: ListView(
                    padding: const EdgeInsets.all(40),
                    children: [info],
                  ),
                ),
              ],
            )
          : ListView(
              padding: EdgeInsets.zero,
              children: [
                AspectRatio(aspectRatio: 3 / 4, child: gallery),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                  child: info,
                ),
              ],
            ),
      // Boutons toujours visibles en bas de l'écran.
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Retour'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _adding ? null : _addToCart,
                    style: FilledButton.styleFrom(
                      backgroundColor: _justAdded
                          ? const Color(0xFF1F7A4D)
                          : AppColors.ink,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: _adding
                          ? const SizedBox.square(
                              key: ValueKey('loading'),
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : _justAdded
                          ? const Row(
                              key: ValueKey('added'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check, size: 18),
                                SizedBox(width: 8),
                                Text('Ajouté'),
                              ],
                            )
                          : const Text(
                              'Ajouter au panier',
                              key: ValueKey('add'),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(BuildContext context) {
    final clothing = _clothing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          [
                Text(
                  clothing.brand.toUpperCase(),
                  style: AppTheme.label(
                    size: 11,
                    color: AppColors.muted,
                    letterSpacing: 2.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(clothing.title, style: AppTheme.display(size: 28)),
                const SizedBox(height: 10),
                PriceTag(clothing: clothing, size: 15),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Tag(label: clothing.category),
                    _Tag(label: clothing.gender),
                    _Tag(label: 'Taille ${clothing.size}'),
                  ],
                ),
                const SizedBox(height: 26),
                Row(
                  children: [
                    Text(
                      'TAILLE',
                      style: AppTheme.label(
                        size: 11,
                        weight: FontWeight.w700,
                        letterSpacing: 2.4,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _showSizeGuide(context),
                      child: const Text('GUIDE DES TAILLES'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final size in clothing.availableSizes)
                      _SizeBox(
                        size: size,
                        selected: size == _size,
                        onTap: () => setState(() => _size = size),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                const Divider(),
                _Accordion(
                  title: 'COMPOSITION ET ENTRETIEN',
                  body:
                      'Matières sélectionnées pour leur qualité et leur durabilité. '
                      'Lavage en machine à 30 °C, repassage doux, ne pas sécher en tambour.',
                ),
                _Accordion(
                  title: 'LIVRAISON ET RETOURS',
                  body:
                      'Livraison à domicile en 2 à 4 jours (offerte dès 50 €), '
                      'retrait gratuit en magasin, retours gratuits sous 30 jours.',
                ),
                _Accordion(
                  title: 'DÉTAILS',
                  body:
                      'Marque : ${clothing.brand}\nCatégorie : ${clothing.category}\n'
                      'Rayon : ${clothing.gender}\nRéférence : ${clothing.id.toUpperCase()}',
                ),
              ]
              .animate(interval: 50.ms)
              .fadeIn(duration: 450.ms)
              .slideY(begin: 0.15, curve: Curves.easeOutCubic),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.clothing,
    required this.controller,
    required this.page,
    required this.onPageChanged,
  });

  final Clothing clothing;
  final PageController controller;
  final int page;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final photos = clothing.gallery;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: controller,
          itemCount: photos.length,
          onPageChanged: onPageChanged,
          itemBuilder: (context, index) {
            final image = InteractiveViewer(
              minScale: 1,
              maxScale: 3,
              child: ClothingImage(photos[index]),
            );
            return index == 0
                ? Hero(tag: 'clothing-${clothing.id}', child: image)
                : image;
          },
        ),
        if (photos.length > 1)
          Positioned(
            right: 16,
            top: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < photos.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    width: 3,
                    height: i == page ? 26 : 10,
                    color: i == page
                        ? AppColors.ink
                        : AppColors.ink.withValues(alpha: 0.25),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SizeBox extends StatelessWidget {
  const _SizeBox({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final String size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      // IntrinsicWidth : la case garde la largeur de son texte (côte à côte).
      child: IntrinsicWidth(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          constraints: const BoxConstraints(minWidth: 54),
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.paper,
            border: Border.all(
              color: selected ? AppColors.ink : AppColors.line,
            ),
          ),
          child: Text(
            size,
            style: AppTheme.label(
              size: 13,
              letterSpacing: 0.8,
              weight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      color: AppColors.mist,
      child: Text(
        label.toUpperCase(),
        style: AppTheme.label(size: 10, letterSpacing: 1.4),
      ),
    );
  }
}

class _Accordion extends StatelessWidget {
  const _Accordion({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: AppColors.ink,
        title: Text(
          title,
          style: AppTheme.label(
            size: 11,
            weight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        children: [
          Text(
            body,
            style: AppTheme.label(
              size: 13,
              color: AppColors.muted,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SizeGuide extends StatelessWidget {
  const _SizeGuide();

  static const _rows = [
    ('XS', '34', '80–84', '62–66'),
    ('S', '36', '84–88', '66–70'),
    ('M', '38', '88–92', '70–74'),
    ('L', '40', '92–96', '74–78'),
    ('XL', '42', '96–100', '78–82'),
  ];

  @override
  Widget build(BuildContext context) {
    TextStyle style(bool header) => AppTheme.label(
      size: 12,
      weight: header ? FontWeight.w700 : FontWeight.w400,
      letterSpacing: 1,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'GUIDE DES TAILLES',
            style: AppTheme.label(
              size: 12,
              weight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Table(
            border: const TableBorder(
              horizontalInside: BorderSide(color: AppColors.line),
            ),
            children: [
              TableRow(
                children: [
                  for (final h in ['TAILLE', 'EU', 'POITRINE', 'TAILLE (cm)'])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(h, style: style(true)),
                    ),
                ],
              ),
              for (final row in _rows)
                TableRow(
                  children: [
                    for (final cell in [row.$1, row.$2, row.$3, row.$4])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(cell, style: style(false)),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
