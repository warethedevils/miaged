import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../state/session_controller.dart';
import '../utils/formatters.dart';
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

  @override
  void initState() {
    super.initState();
    final session = context.read<SessionController>();
    _fill(session.user);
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
    for (final controller in [
      _login,
      _password,
      _birthday,
      _address,
      _postalCode,
      _city,
    ]) {
      controller.dispose();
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
    final messenger = ScaffoldMessenger.of(context);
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
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil enregistré ✔')),
      );
    } catch (error) {
      debugPrint('[MIAGED] Enregistrement du profil impossible : $error');
      messenger.showSnackBar(
        const SnackBar(content: Text('Enregistrement impossible, réessayez.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _logout() {
    context.read<SessionController>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _openAddClothing() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AddClothingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mon profil'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Valider',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _login,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Login',
                    prefixIcon: Icon(Icons.person_outline),
                    suffixIcon: Icon(Icons.lock, size: 18),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscurePassword,
                  validator: (value) => (value == null || value.isEmpty)
                      ? 'Le mot de passe ne peut pas être vide'
                      : null,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.key_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _birthday,
                  readOnly: true,
                  onTap: _pickBirthday,
                  decoration: const InputDecoration(
                    labelText: 'Anniversaire',
                    hintText: 'jj/mm/aaaa',
                    prefixIcon: Icon(Icons.cake_outlined),
                    suffixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _address,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Adresse',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 14),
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
                    prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _city,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.tonalIcon(
                  onPressed: _openAddClothing,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Ajouter un vêtement'),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: colors.error),
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
