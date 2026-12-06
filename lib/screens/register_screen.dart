import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../repositories/user_repository.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/routes.dart';
import 'home_screen.dart';

/// Inscription : crée un compte dans la collection `users`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _birthday = TextEditingController();
  final _address = TextEditingController();
  final _postalCode = TextEditingController();
  final _city = TextEditingController();
  bool _obscure = true;
  bool _acceptTerms = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _login,
      _password,
      _confirm,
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

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      showMessage(context, 'Veuillez accepter les conditions générales.');
      return;
    }
    setState(() => _saving = true);
    try {
      final login = _login.text.trim();
      await context.read<SessionController>().register(
        AppUser(
          id: login,
          login: login,
          password: _password.text,
          birthday: _birthday.text.trim(),
          address: _address.text.trim(),
          postalCode: _postalCode.text.trim(),
          city: _city.text.trim(),
        ),
      );
      if (!mounted) return;
      showMessage(context, 'Bienvenue chez MIAGED, $login !');
      Navigator.of(context)
          .pushAndRemoveUntil(fadeRoute(const HomeScreen()), (_) => false);
    } on LoginAlreadyUsedException catch (error) {
      if (mounted) showMessage(context, error.toString());
    } catch (error) {
      debugPrint('[MIAGED] Inscription impossible : $error');
      if (mounted) showMessage(context, 'Inscription impossible, réessayez.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CRÉER UN COMPTE')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
              children:
                  [
                        Text(
                          'Rejoignez MIAGED',
                          style: AppTheme.display(
                            size: 34,
                            style: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Suivez vos commandes, enregistrez vos adresses et profitez '
                          'des ventes privées.',
                          style: AppTheme.label(
                            size: 13,
                            color: AppColors.muted,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _Section('IDENTIFIANTS'),
                        TextFormField(
                          key: const Key('register-login'),
                          controller: _login,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'[\s/]')),
                          ],
                          validator: (value) {
                            final login = value?.trim() ?? '';
                            if (login.isEmpty) return 'Champ obligatoire';
                            if (login.length < 3) return '3 caractères minimum';
                            return null;
                          },
                          decoration: const InputDecoration(labelText: 'Login'),
                        ),
                        TextFormField(
                          key: const Key('register-password'),
                          controller: _password,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.next,
                          validator: (value) => (value ?? '').length < 6
                              ? '6 caractères minimum'
                              : null,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        TextFormField(
                          key: const Key('register-confirm'),
                          controller: _confirm,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.next,
                          validator: (value) => value != _password.text
                              ? 'Les mots de passe ne correspondent pas'
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Confirmer le password',
                          ),
                        ),
                        const SizedBox(height: 24),
                        _Section('INFORMATIONS PERSONNELLES'),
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
                          validator: _required,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Adresse',
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: _postalCode,
                                validator: _required,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(5),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'Code postal',
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 3,
                              child: TextFormField(
                                controller: _city,
                                validator: _required,
                                decoration: const InputDecoration(
                                  labelText: 'Ville',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        CheckboxListTile(
                          value: _acceptTerms,
                          onChanged: (value) =>
                              setState(() => _acceptTerms = value ?? false),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: AppColors.ink,
                          title: Text(
                            'J\'accepte les conditions générales et la politique de confidentialité.',
                            style: AppTheme.label(size: 12, letterSpacing: 0.2),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FilledButton(
                          key: const Key('register-submit'),
                          onPressed: _saving ? null : _submit,
                          child: _saving
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('CRÉER MON COMPTE'),
                        ),
                      ]
                      .animate(interval: 35.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.2, curve: Curves.easeOutCubic),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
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
