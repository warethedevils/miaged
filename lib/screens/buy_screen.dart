import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/seed_data.dart';
import '../models/clothing.dart';
import '../repositories/clothing_repository.dart';
import '../theme/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/empty_state.dart';
import '../widgets/ken_burns_image.dart';
import '../widgets/marquee.dart';
import '../widgets/miaged_logo.dart';
import '../widgets/product_tile.dart';
import 'clothing_detail_screen.dart';

/// Rayons affichés en haut de la page « Acheter ».
enum ShopSection {
  women('FEMME'),
  men('HOMME'),
  sale('SOLDES');

  const ShopSection(this.label);
  final String label;

  bool matches(Clothing clothing) => switch (this) {
    ShopSection.women => clothing.gender == Genders.women,
    ShopSection.men => clothing.gender == Genders.men,
    ShopSection.sale => clothing.isOnSale,
  };
}

/// US#2 : liste des vêtements disponibles (onglet « Acheter »).
class BuyScreen extends StatefulWidget {
  const BuyScreen({super.key});

  @override
  State<BuyScreen> createState() => _BuyScreenState();
}

class _BuyScreenState extends State<BuyScreen> {
  late final Stream<List<Clothing>> _clothes;
  ShopSection _section = ShopSection.women;
  String? _category;

  @override
  void initState() {
    super.initState();
    _clothes = context.read<ClothingRepository>().watchAll();
  }

  void _openDetail(Clothing clothing) {
    Navigator.of(context)
        .push(fadeRoute(ClothingDetailScreen(clothing: clothing)));
  }

  void _selectSection(ShopSection section) => setState(() {
    _section = section;
    _category = null;
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 56,
        title: const MiagedWordmark(size: 22),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: _SectionTabs(selected: _section, onSelected: _selectSection),
        ),
      ),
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
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 1.5),
            );
          }

          final inSection = snapshot.data!.where(_section.matches).toList();
          final categories = ClothingCategories.all
              .where((c) => inSection.any((clothing) => clothing.category == c))
              .toList();
          final visible = _category == null
              ? inSection
              : inSection.where((c) => c.category == _category).toList();

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: CustomScrollView(
              key: ValueKey('${_section.name}-$_category'),
              slivers: [
                SliverToBoxAdapter(
                  child: Marquee(
                    text:
                        'SOLDES JUSQU\'À -40 %     •     LIVRAISON OFFERTE DÈS 50 €     •     '
                        'RETRAIT GRATUIT EN MAGASIN     •     RETOURS SOUS 30 JOURS',
                    style: AppTheme.label(
                      size: 11,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                    background: _section == ShopSection.sale
                        ? AppColors.sale
                        : AppColors.ink,
                  ),
                ),
                SliverToBoxAdapter(child: _HeroCarousel(section: _section)),
                SliverToBoxAdapter(
                  child: _CategoryTabs(
                    categories: categories,
                    selected: _category,
                    onSelected: (category) =>
                        setState(() => _category = category),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                    child: Text(
                      '${visible.length} ARTICLE${visible.length > 1 ? 'S' : ''}',
                      style: AppTheme.label(
                        size: 10,
                        color: AppColors.muted,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
                if (visible.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.checkroom_outlined,
                      title: 'Aucun article dans ce rayon',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.crossAxisExtent;
                        final columns = width >= 1100
                            ? 4
                            : (width >= 700 ? 3 : 2);
                        return SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 26,
                                // Image 3:4 + texte sous l'image.
                                mainAxisExtent:
                                    (width - 10 * (columns - 1)) /
                                        columns *
                                        4 /
                                        3 +
                                    62,
                              ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final clothing = visible[index];
                            return ProductTile(
                                  key: ValueKey(clothing.id),
                                  clothing: clothing,
                                  onTap: () => _openDetail(clothing),
                                )
                                .animate(delay: (40 * (index % 8)).ms)
                                .fadeIn(duration: 500.ms)
                                .slideY(
                                  begin: 0.08,
                                  curve: Curves.easeOutCubic,
                                );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Onglets FEMME / HOMME / SOLDES avec soulignement animé.
class _SectionTabs extends StatelessWidget {
  const _SectionTabs({required this.selected, required this.onSelected});

  final ShopSection selected;
  final ValueChanged<ShopSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final section in ShopSection.values)
            InkWell(
              onTap: () => onSelected(section),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 250),
                      style: AppTheme.label(
                        size: 13,
                        letterSpacing: 2.6,
                        weight: section == selected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: section == ShopSection.sale
                            ? AppColors.sale
                            : (section == selected
                                  ? AppColors.ink
                                  : AppColors.muted),
                      ),
                      child: Text(section.label),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      height: 2,
                      width: section == selected ? 28 : 0,
                      color: section == ShopSection.sale
                          ? AppColors.sale
                          : AppColors.ink,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bannière plein écran qui défile automatiquement, avec zoom lent sur les
/// photos, texte animé et indicateurs de progression façon « stories ».
class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel({required this.section});

  final ShopSection section;

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  static const _slideDuration = Duration(seconds: 5);
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  static const Map<ShopSection, List<(String, String)>> _texts = {
    ShopSection.women: [
      ('NOUVELLE COLLECTION', 'Manteaux\n& trenchs'),
      ('L\'ESSENTIEL', 'Le vestiaire\nde la saison'),
      ('ÉDITION LIMITÉE', 'Robes\nlégères'),
    ],
    ShopSection.men: [
      ('NOUVELLE COLLECTION', 'Cuir\n& caractère'),
      ('CASUAL', 'Les basiques\nréinventés'),
      ('TAILORING', 'L\'art\ndu costume'),
    ],
    ShopSection.sale: [
      ('JUSQU\'À -40 %', 'Les soldes\nsont là'),
      ('DERNIÈRES PIÈCES', 'Vite, avant\nqu\'il soit trop tard'),
    ],
  };

  List<String> get _photos => switch (widget.section) {
    ShopSection.women => heroPhotos[Genders.women]!,
    ShopSection.men => heroPhotos[Genders.men]!,
    ShopSection.sale => heroPhotos['Soldes']!,
  };

  /// Défilement automatique, désactivé si l'utilisateur réduit les animations.
  bool _autoPlay = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _autoPlay = !MediaQuery.disableAnimationsOf(context);
    if (_autoPlay && _timer == null) _startTimer();
  }

  @override
  void didUpdateWidget(covariant _HeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section != widget.section) {
      _page = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (!_autoPlay) return;
    _timer = Timer.periodic(_slideDuration, (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _photos.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = width >= 900 ? 480.0 : width * 1.05;
    final texts = _texts[widget.section]!;
    final isSale = widget.section == ShopSection.sale;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _photos.length,
            onPageChanged: (page) {
              setState(() => _page = page);
              _startTimer();
            },
            itemBuilder: (context, index) => KenBurnsImage(
              unsplashPhoto(_photos[index], width: 1200),
              reverse: index.isOdd,
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0x99000000)],
                  stops: [0.45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: 22,
            right: 22,
            bottom: 34,
            child: IgnorePointer(
              child: Column(
                key: ValueKey('${widget.section.name}-$_page'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    [
                          Text(
                            texts[_page % texts.length].$1,
                            style: AppTheme.label(
                              size: 11,
                              letterSpacing: 4,
                              color: isSale
                                  ? const Color(0xFFFF8A95)
                                  : Colors.white70,
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            texts[_page % texts.length].$2,
                            style: AppTheme.display(
                              size: width >= 900 ? 56 : 40,
                              color: Colors.white,
                            ),
                          ),
                        ]
                        .animate(interval: 140.ms)
                        .fadeIn(duration: 700.ms)
                        .slideY(begin: 0.35, curve: Curves.easeOutCubic),
              ),
            ),
          ),
          // Indicateurs de progression.
          Positioned(
            left: 22,
            right: 22,
            bottom: 16,
            child: Row(
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      color: Colors.white30,
                      alignment: Alignment.centerLeft,
                      child: i == _page && _autoPlay
                          ? Container(color: Colors.white)
                                .animate(
                                  key: ValueKey(
                                    'bar-${widget.section.name}-$_page',
                                  ),
                                )
                                .scaleX(
                                  begin: 0,
                                  end: 1,
                                  alignment: Alignment.centerLeft,
                                  duration: _slideDuration,
                                )
                          : (i <= _page
                                ? Container(color: Colors.white)
                                : null),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sous-catégories en texte, façon catalogue (TOUT VOIR, HAUT, ROBE…).
class _CategoryTabs extends StatelessWidget {
  const _CategoryTabs({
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
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [
          for (final category in [null, ...categories])
            InkWell(
              onTap: () => onSelected(category),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Text(
                    (category ?? 'Tout voir').toUpperCase(),
                    style: AppTheme.label(
                      size: 12,
                      letterSpacing: 1.4,
                      weight: selected == category
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: selected == category
                          ? AppColors.ink
                          : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
