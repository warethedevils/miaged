import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../models/order.dart';
import '../repositories/order_repository.dart';
import '../state/session_controller.dart';
import '../state/settings_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/routes.dart';
import '../widgets/brand_icons.dart';
import '../widgets/clothing_image.dart';
import 'add_clothing_screen.dart';
import 'login_screen.dart';

/// US#5 : profil de l'utilisateur connecté (+ accès à l'US#6).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _birthday = TextEditingController();
  final _address = TextEditingController();
  final _postalCode = TextEditingController();
  final _city = TextEditingController();

  bool _obscurePassword = true;
  bool _saving = false;
  Stream<List<ShopOrder>>? _orders;

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionController>();
    _fill(session.user);
    final userId = session.user?.id;
    if (userId != null) _orders = context.read<OrderRepository>().watch(userId);
    // Données toujours relues depuis la base (critère d'acceptance #1).
    session.refreshProfile().then(_fill).catchError((Object error) {
      debugPrint('[MIAGED] Lecture du profil impossible : $error');
      return null;
    });
  }

  void _fill(AppUser? user) {
    if (user == null || !mounted) return;
    _login.text = user.login;
    _password.text = user.password;
    _birthday.text = user.birthday;
    _address.text = user.address;
    _postalCode.text = user.postalCode;
    _city.text = user.city;
  }

  @override
  void dispose() {
    for (final c in [
      _login,
      _password,
      _birthday,
      _address,
      _postalCode,
      _city,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDate(_birthday.text) ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Date d\'anniversaire',
    );
    if (picked != null) _birthday.text = formatDate(picked);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final session = context.read<SessionController>();
    final user = session.user;
    if (user == null) return;

    setState(() => _saving = true);
    try {
      await session.updateProfile(
        user.copyWith(
          password: _password.text,
          birthday: _birthday.text.trim(),
          address: _address.text.trim(),
          postalCode: _postalCode.text.trim(),
          city: _city.text.trim(),
        ),
      );
      if (mounted) showMessage(context, 'Profil enregistré');
    } catch (error) {
      debugPrint('[MIAGED] Enregistrement du profil impossible : $error');
      if (mounted) {
        showMessage(context, 'Enregistrement impossible, réessayez.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _logout() {
    context.read<SessionController>().logout();
    Navigator.of(context)
        .pushAndRemoveUntil(fadeRoute(const LoginScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionController>().user;
    final settings = context.watch<SettingsController>();
    final isPasswordAccount = user?.provider == AuthProviders.password;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Valider'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                if (user != null) _ProfileHeader(user: user),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _SectionTitle('MES INFORMATIONS'),
                      TextFormField(
                        controller: _login,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Login',
                          suffixIcon: Icon(Icons.lock_outline, size: 16),
                        ),
                      ),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscurePassword,
                        enabled: isPasswordAccount,
                        validator: (value) =>
                            isPasswordAccount &&
                                (value == null || value.isEmpty)
                            ? 'Le mot de passe ne peut pas être vide'
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          helperText: isPasswordAccount
                              ? null
                              : 'Compte connecté via ${user?.provider == AuthProviders.apple ? 'Apple' : 'Google'}',
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 20,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: _birthday,
                        readOnly: true,
                        onTap: _pickBirthday,
                        decoration: const InputDecoration(
                          labelText: 'Anniversaire',
                          hintText: 'jj/mm/aaaa',
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                        ),
                      ),
                      TextFormField(
                        controller: _address,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(labelText: 'Adresse'),
                      ),
                      TextFormField(
                        controller: _postalCode,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(5),
                        ],
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Code postal',
                        ),
                      ),
                      TextFormField(
                        controller: _city,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(labelText: 'Ville'),
                      ),
                      const SizedBox(height: 32),
                      const _SectionTitle('MES COMMANDES'),
                      _OrdersList(orders: _orders),
                      const SizedBox(height: 28),
                      const _SectionTitle('BOUTIQUE'),
                      OutlinedButton.icon(
                        onPressed: () =>
                            Navigator.of(context)
                                .push(fadeRoute(const AddClothingScreen())),
                        icon: const Icon(Icons.add_a_photo_outlined, size: 20),
                        label: const Text('Ajouter un vêtement'),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.checkoutEnabled,
                        onChanged: (value) => settings.checkoutEnabled = value,
                        title: Text(
                          'Activer la commande et le paiement',
                          style: AppTheme.label(
                            size: 13,
                            letterSpacing: 0.2,
                            weight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Ajoute le bouton « Commander » au panier (livraison, paiement simulé).',
                          style: AppTheme.label(
                            size: 11,
                            color: AppColors.muted,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.sale,
                        ),
                        onPressed: _logout,
                        icon: const Icon(Icons.logout, size: 20),
                        label: const Text('Se déconnecter'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final initial = user.greetingName.isEmpty
        ? '?'
        : user.greetingName[0].toUpperCase();
    return Container(
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white54),
            ),
            child: Text(
              initial,
              style: AppTheme.display(size: 28, color: Colors.white),
            ),
          ).animate().scale(
            begin: const Offset(0.6, 0.6),
            duration: 600.ms,
            curve: Curves.easeOutBack,
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
                  [
                        Text(
                          'Bonjour,',
                          style: AppTheme.label(
                            size: 11,
                            color: Colors.white60,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          user.greetingName,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.display(
                            size: 28,
                            color: Colors.white,
                            style: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            if (user.provider == AuthProviders.google) ...[
                              const GoogleLogo(size: 12),
                              const SizedBox(width: 6),
                            ],
                            if (user.provider == AuthProviders.apple) ...[
                              const Icon(
                                Icons.apple,
                                size: 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                user.login,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.label(
                                  size: 11,
                                  color: Colors.white60,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ]
                      .animate(interval: 80.ms)
                      .fadeIn(duration: 450.ms)
                      .slideX(begin: 0.1, curve: Curves.easeOutCubic),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: AppTheme.label(
          size: 11,
          weight: FontWeight.w700,
          letterSpacing: 2.4,
        ),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({required this.orders});

  final Stream<List<ShopOrder>>? orders;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ShopOrder>>(
      stream: orders,
      builder: (context, snapshot) {
        final list = snapshot.data ?? const <ShopOrder>[];
        if (list.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Aucune commande pour le moment.',
              style: AppTheme.label(
                size: 12,
                color: AppColors.muted,
                letterSpacing: 0.2,
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final order in list)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 46,
                      height: 60,
                      child: ClothingImage(
                        order.items.isEmpty ? '' : order.items.first.image,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.reference,
                            style: AppTheme.label(
                              size: 12,
                              weight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                          Text(
                            '${formatDate(order.createdAt!)} · ${order.items.length} article(s) · ${order.delivery.label}',
                            style: AppTheme.label(
                              size: 11,
                              color: AppColors.muted,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatPrice(order.total),
                      style: AppTheme.label(
                        size: 13,
                        weight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
