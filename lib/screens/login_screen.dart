import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/seed_data.dart';
import '../services/social_auth_service.dart';
import '../state/session_controller.dart';
import '../theme/app_theme.dart';
import '../utils/routes.dart';
import '../widgets/brand_icons.dart';
import '../widgets/ken_burns_image.dart';
import '../widgets/miaged_logo.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// US#1 : écran de connexion.
///
/// Photo d'ambiance animée en fond, formulaire Login / Password,
/// connexion Google ou Apple et accès à l'inscription.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String appName = 'MIAGED';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  /// Action en cours ('password', 'google', 'apple') ou null.
  String? _loading;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading != null) return;
    FocusScope.of(context).unfocus();
    final login = _loginController.text;
    final password = _passwordController.text;

    if (login.trim().isEmpty || password.isEmpty) {
      debugPrint('[MIAGED] Connexion : login ou mot de passe vide.');
      showMessage(
        context,
        'Veuillez saisir votre login et votre mot de passe.',
      );
      return;
    }

    await _run('password', () async {
      final success = await context.read<SessionController>().login(
        login,
        password,
      );
      if (!success) {
        debugPrint('[MIAGED] Connexion échouée pour "$login".');
        if (mounted) showMessage(context, 'Login ou mot de passe incorrect.');
      }
      return success;
    });
  }

  Future<void> _social(String provider) async {
    final session = context.read<SessionController>();
    await _run(
      provider,
      provider == 'apple' ? session.loginWithApple : session.loginWithGoogle,
    );
  }

  /// Exécute une tentative de connexion et ouvre l'accueil si elle réussit.
  Future<void> _run(String action, Future<bool> Function() attempt) async {
    if (_loading != null) return;
    setState(() => _loading = action);
    try {
      final success = await attempt();
      if (success && mounted) {
        Navigator.of(context).pushReplacement(fadeRoute(const HomeScreen()));
      }
    } on SocialAuthException catch (error) {
      if (mounted) showMessage(context, error.message);
    } catch (error) {
      debugPrint('[MIAGED] Erreur de connexion : $error');
      if (mounted) {
        showMessage(context, 'Connexion impossible. Vérifiez votre réseau.');
      }
    } finally {
      if (mounted) setState(() => _loading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final background = Stack(
      fit: StackFit.expand,
      children: [
        KenBurnsImage(unsplashPhoto(loginBackgroundPhoto, width: 1400)),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x99000000), Color(0x22000000), Color(0xCC000000)],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: AppColors.ink,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        // HeaderBar contenant le nom de l'application (critère #1).
        title: const MiagedWordmark(size: 22, color: Colors.white)
            .animate()
            .fadeIn(duration: 800.ms)
            .slideY(begin: -0.4, curve: Curves.easeOutCubic),
      ),
      body: wide
          ? Row(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      background,
                      const Align(
                        alignment: Alignment(-1, 0.6),
                        child: _Tagline(),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 480,
                  child: ColoredBox(
                    color: AppColors.paper,
                    child: Center(
                      child: SingleChildScrollView(child: _buildForm()),
                    ),
                  ),
                ),
              ],
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                background,
                // L'accroche occupe l'espace libre au-dessus du formulaire ;
                // l'ensemble défile si l'écran est trop petit (clavier ouvert).
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const Expanded(
                              child: Align(
                                alignment: Alignment.bottomLeft,
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: 100,
                                    bottom: 24,
                                  ),
                                  child: _Tagline(),
                                ),
                              ),
                            ),
                            Container(
                                  color: AppColors.paper,
                                  child: SafeArea(
                                    top: false,
                                    child: _buildForm(),
                                  ),
                                )
                                .animate()
                                .slideY(
                                  begin: 0.25,
                                  duration: 700.ms,
                                  curve: Curves.easeOutCubic,
                                )
                                .fadeIn(duration: 500.ms),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 20),
      child: AutofillGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children:
              [
                    Text(
                      'CONNEXION',
                      style: AppTheme.label(
                        size: 13,
                        weight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Accédez à votre compte et à vos favoris.',
                      style: AppTheme.label(
                        size: 13,
                        color: AppColors.muted,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      key: const Key('login-field'),
                      controller: _loginController,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(labelText: 'Login'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('password-field'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword ? 'Afficher' : 'Masquer',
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
                    const SizedBox(height: 26),
                    FilledButton(
                      onPressed: _loading == null ? _submit : null,
                      child: _loading == 'password'
                          ? const _ButtonLoader(color: Colors.white)
                          : const Text('Se connecter'),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OU',
                            style: AppTheme.label(
                              size: 11,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: _loading == null
                          ? () => _social('google')
                          : null,
                      icon: _loading == 'google'
                          ? const _ButtonLoader()
                          : const GoogleLogo(),
                      label: const Text('Continuer avec Google'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _loading == null
                          ? () => _social('apple')
                          : null,
                      icon: _loading == 'apple'
                          ? const _ButtonLoader()
                          : const Icon(Icons.apple, size: 22),
                      label: const Text('Continuer avec Apple'),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Pas encore de compte ?',
                          style: AppTheme.label(
                            size: 12,
                            color: AppColors.muted,
                            letterSpacing: 0.2,
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.of(context)
                                  .push(fadeRoute(const RegisterScreen())),
                          child: const Text('CRÉER UN COMPTE'),
                        ),
                      ],
                    ),
                  ]
                  .animate(interval: 60.ms, delay: 250.ms)
                  .fadeIn(duration: 450.ms)
                  .slideY(begin: 0.3, curve: Curves.easeOutCubic),
        ),
      ),
    );
  }
}

class _Tagline extends StatelessWidget {
  const _Tagline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children:
            [
                  Text(
                    'NOUVELLE COLLECTION',
                    style: AppTheme.label(
                      size: 11,
                      color: Colors.white70,
                      letterSpacing: 4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'L\'élégance\nau quotidien',
                    style: AppTheme.display(
                      size: 44,
                      color: Colors.white,
                      style: FontStyle.italic,
                    ),
                  ),
                ]
                .animate(interval: 180.ms, delay: 300.ms)
                .fadeIn(duration: 900.ms)
                .slideX(begin: -0.15, curve: Curves.easeOutCubic),
      ),
    );
  }
}

class _ButtonLoader extends StatelessWidget {
  const _ButtonLoader({this.color = AppColors.ink});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: color),
    );
  }
}
