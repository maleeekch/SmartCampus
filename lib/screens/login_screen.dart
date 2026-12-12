import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../theme/app_text_styles.dart';
import '../utils/validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/error_banner.dart';

/// Écran de connexion.
///
/// Notions démontrées : Form + `GlobalKey<FormState>`, TextFormField +
/// TextEditingController, validation, Checkbox, setState, Provider,
/// Navigator.pushNamed avec **retour de données** depuis l'inscription.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.initialEmail});

  /// Email à pré-remplir (passé en argument de route).
  final String? initialEmail;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // La clé donne accès à l'état du Form pour lancer la validation de tous
  // ses champs d'un coup : _formKey.currentState!.validate().
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _rememberMe = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pré-remplissage : email reçu en argument, sinon dernier email utilisé.
    _emailController.text =
        widget.initialEmail ?? context.read<AuthProvider>().lastEmail ?? '';
  }

  @override
  void dispose() {
    // Les contrôleurs doivent être libérés pour éviter les fuites mémoire.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus(); // Ferme le clavier
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      await context.read<AuthProvider>().login(
        email: _emailController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
      if (!mounted) return;
      // On vide la pile : après connexion, « retour » ne ramène pas ici.
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.home,
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _openRegister() async {
    // pushNamed renvoie un Future qui se termine quand l'écran
    // d'inscription appelle Navigator.pop(context, email).
    final String? createdEmail = await Navigator.pushNamed<String>(
      context,
      AppRoutes.register,
    );
    if (!mounted || createdEmail == null) return;

    setState(() {
      _emailController.text = createdEmail;
      _passwordController.clear();
      _error = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Compte créé ! Connectez-vous avec votre mot de passe.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // context.watch : l'écran se reconstruit quand isLoading change.
    final bool isLoading = context.watch<AuthProvider>().isLoading;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'Bon retour !',
              subtitle:
                  'Connectez-vous pour retrouver vos cours, devoirs et examens.',
            ),
            Center(
              // Sur tablette, le formulaire ne s'étire pas sur toute la largeur.
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Form(
                    key: _formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CustomTextField(
                            controller: _emailController,
                            label: 'Email',
                            hint: 'prenom.nom@exemple.tn',
                            icon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 18),
                          PasswordField(
                            controller: _passwordController,
                            textInputAction: TextInputAction.done,
                            // Le mot de passe est seulement requis ici : les
                            // règles de robustesse s'appliquent à l'inscription.
                            validator: (v) => Validators.requiredField(
                              v,
                              field: 'Le mot de passe',
                            ),
                            onFieldSubmitted: (_) => _submit(),
                          ),
                          const SizedBox(height: 8),
                          // Checkbox + InkWell : toute la ligne est cliquable.
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () =>
                                setState(() => _rememberMe = !_rememberMe),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) => setState(
                                    () => _rememberMe = value ?? false,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    'Rester connecté',
                                    style: AppTextStyles.body.copyWith(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ErrorBanner(
                            message: _error,
                            onClose: () => setState(() => _error = null),
                          ),
                          CustomButton(
                            label: 'Se connecter',
                            icon: Icons.arrow_forward_rounded,
                            isLoading: isLoading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 20),
                          // Wrap plutôt que Row : si la ligne est trop large
                          // (petit écran, grande taille de police système),
                          // le bouton passe à la ligne au lieu de déborder.
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Pas encore de compte ?',
                                style: AppTextStyles.body,
                              ),
                              TextButton(
                                onPressed: isLoading ? null : _openRegister,
                                child: const Text('Créer un compte'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
