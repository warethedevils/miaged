import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/clothing.dart';
import '../repositories/clothing_repository.dart';
import '../services/clothing_classifier.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// US#6 : ajout d'un nouveau vêtement.
///
/// La catégorie n'est pas éditable : elle est déterminée par l'IA (Gemini)
/// dès que la photo est choisie.
class AddClothingScreen extends StatefulWidget {
  const AddClothingScreen({super.key});

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _size = TextEditingController();
  final _brand = TextEditingController();
  final _price = TextEditingController();

  Uint8List? _imageBytes;
  String _mimeType = 'image/jpeg';
  bool _analyzing = false;
  String? _analysisError;
  bool _saving = false;

  /// Rayon dans lequel le vêtement sera proposé.
  String _gender = Genders.women;

  /// Incrémenté à chaque nouvelle photo pour ignorer les analyses obsolètes.
  int _analysisRequest = 0;

  bool get _hasCategory => _category.text.isNotEmpty;

  @override
  void dispose() {
    for (final controller in [_title, _category, _size, _brand, _price]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _chooseImage() async {
    final source = kIsWeb ? ImageSource.gallery : await _askImageSource();
    if (source == null) return;

    final XFile? file;
    try {
      // Image redimensionnée et compressée : elle est stockée dans Firestore.
      file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 75,
      );
    } catch (error) {
      debugPrint('[MIAGED] Sélection d\'image impossible : $error');
      _showMessage('Impossible d\'accéder aux images.');
      return;
    }
    if (file == null) return;

    final bytes = await file.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _mimeType = detectImageMimeType(bytes);
      _category.clear();
    });
    await _analyze();
  }

  Future<ImageSource?> _askImageSource() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _analyze() async {
    final bytes = _imageBytes;
    if (bytes == null) return;
    final request = ++_analysisRequest;

    setState(() {
      _analyzing = true;
      _analysisError = null;
    });
    try {
      final analysis = await context.read<ClothingClassifier>().analyze(
        bytes,
        _mimeType,
      );
      if (!mounted || request != _analysisRequest) return;
      setState(() {
        if (!analysis.isClothing) {
          _analysisError =
              'Aucun vêtement détecté sur cette photo. '
              'Choisissez une autre image.';
          return;
        }
        _category.text = analysis.category;
        if (_title.text.trim().isEmpty && analysis.suggestedTitle.isNotEmpty) {
          _title.text = analysis.suggestedTitle;
        }
      });
    } on ClothingClassificationException catch (error) {
      if (!mounted || request != _analysisRequest) return;
      setState(() => _analysisError = error.message);
    } finally {
      if (mounted && request == _analysisRequest) {
        setState(() => _analyzing = false);
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final formValid = _formKey.currentState!.validate();
    if (_imageBytes == null) {
      _showMessage('Ajoutez une photo du vêtement.');
      return;
    }
    if (!_hasCategory) {
      _showMessage('La catégorie n\'a pas encore été déterminée.');
      return;
    }
    if (!formValid) return;

    final user = context.read<SessionController>().user;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _saving = true);
    try {
      await context.read<ClothingRepository>().add(
        Clothing(
          id: '',
          title: _title.text.trim(),
          category: _category.text,
          size: _size.text.trim(),
          brand: _brand.text.trim(),
          price: parsePrice(_price.text)!,
          image: 'data:$_mimeType;base64,${base64Encode(_imageBytes!)}',
          gender: _gender,
          createdBy: user?.login,
        ),
      );
      messenger.showSnackBar(
        SnackBar(content: Text('« ${_title.text.trim()} » est en vente !')),
      );
      navigator.pop();
    } catch (error) {
      debugPrint('[MIAGED] Enregistrement du vêtement impossible : $error');
      _showMessage('Enregistrement impossible, réessayez.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    final canSave = !_saving && !_analyzing && _hasCategory;
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau vêtement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _ImagePickerArea(
                  bytes: _imageBytes,
                  onTap: _saving ? null : _chooseImage,
                ),
                const SizedBox(height: 12),
                _AnalysisStatus(
                  analyzing: _analyzing,
                  error: _analysisError,
                  category: _category.text,
                  onRetry: _analyze,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _title,
                  validator: _required,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _category,
                  readOnly: true,
                  enableInteractiveSelection: false,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie (déterminée par l\'IA)',
                    hintText: 'Ajoutez une photo',
                    prefixIcon: Icon(Icons.auto_awesome),
                    suffixIcon: Icon(Icons.lock, size: 18),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final gender in Genders.all) ...[
                      Expanded(
                        child: ChoiceChip(
                          label: SizedBox(
                            width: double.infinity,
                            child: Text(
                              gender.toUpperCase(),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          selected: _gender == gender,
                          labelStyle: AppTheme.label(
                            size: 12,
                            weight: FontWeight.w600,
                            color: _gender == gender
                                ? Colors.white
                                : AppColors.ink,
                          ),
                          onSelected: (_) => setState(() => _gender = gender),
                        ),
                      ),
                      if (gender != Genders.all.last) const SizedBox(width: 10),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _size,
                  validator: _required,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Taille',
                    hintText: 'S, M, L, 38, 42…',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _brand,
                  validator: _required,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Marque',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [priceInputFormatter],
                  validator: (value) {
                    final price = parsePrice(value ?? '');
                    if (price == null) return 'Prix invalide';
                    if (price <= 0) return 'Le prix doit être positif';
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'Prix',
                    prefixIcon: Icon(Icons.euro),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: canSave ? _save : null,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Valider'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePickerArea extends StatelessWidget {
  const _ImagePickerArea({required this.bytes, required this.onTap});

  final Uint8List? bytes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Material(
        color: colors.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: bytes == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_a_photo_outlined,
                      size: 48,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ajouter une photo',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Text(
                      'L\'IA déterminera la catégorie',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(bytes!, fit: BoxFit.cover),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 40),
                        ),
                        onPressed: onTap,
                        icon: const Icon(Icons.swap_horiz),
                        label: const Text('Changer'),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AnalysisStatus extends StatelessWidget {
  const _AnalysisStatus({
    required this.analyzing,
    required this.error,
    required this.category,
    required this.onRetry,
  });

  final bool analyzing;
  final String? error;
  final String category;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (analyzing) {
      return const _StatusLine(
        leading: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        text: 'Analyse de la photo par l\'IA…',
      );
    }
    if (error != null) {
      return _StatusLine(
        leading: Icon(Icons.error_outline, color: colors.error),
        text: error!,
        action: TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      );
    }
    if (category.isNotEmpty) {
      return _StatusLine(
        leading: Icon(Icons.auto_awesome, color: colors.primary),
        text: 'Catégorie détectée : $category',
      );
    }
    return const SizedBox.shrink();
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.leading, required this.text, this.action});

  final Widget leading;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
        ?action,
      ],
    );
  }
}
