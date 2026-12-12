import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/auth_header.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/error_banner.dart';
import '../widgets/password_strength_bar.dart';

/// Écran d'inscription d'un étudiant.
///
/// Notions démontrées : Form/GlobalKey, TextFormField, DropdownButtonFormField,
/// RadioGroup + RadioListTile, CheckboxListTile validée via FormField,
/// onChanged, et **retour de données** avec Navigator.pop(context, email).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  String? _program;
  StudyLevel _level = StudyLevel.l1;
  bool _acceptedTerms = false;
  String _password = ''; // Copie locale pour la barre de robustesse
  String? _error;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez corriger les champs en rouge.')),
      );
      return;
    }

    try {
      final UserModel user = await context.read<AuthProvider>().register(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        program: _program!,
        level: _level,
      );
      if (!mounted) return;
      // Retour de données : l'écran de connexion reçoit l'email créé.
      Navigator.pop(context, user.email);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  void _showTerms() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Conditions d'utilisation"),
        content: const Text(
          'SmartCampus est une application de démonstration réalisée dans le '
          'cadre d\'un projet universitaire.\n\n'
          '• Vos données (compte, devoirs, préférences) sont enregistrées '
          'uniquement sur cet appareil.\n'
          '• Le mot de passe est stocké sous forme d\'empreinte (SHA-256), '
          'jamais en clair.\n'
          '• Les cours, examens et événements affichés sont des données de '
          'démonstration et non des informations officielles de '
          'l\'établissement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Fermer'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _acceptedTerms = true);
              Navigator.pop(dialogContext);
            },
            child: const Text("J'accepte"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = context.watch<AuthProvider>().isLoading;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              title: 'Créer un compte',
              subtitle:
                  'Quelques informations pour personnaliser votre espace.',
              showBack: true,
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _SectionTitle('Identité'),
                        // Row + Expanded : deux champs côte à côte qui se
                        // partagent la largeur disponible.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomTextField(
                                controller: _firstNameController,
                                label: 'Prénom',
                                hint: 'Malek',
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.givenName],
                                validator: (v) =>
                                    Validators.name(v, field: 'Le prénom'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CustomTextField(
                                controller: _lastNameController,
                                label: 'Nom',
                                hint: 'Ben Ali',
                                textCapitalization: TextCapitalization.words,
                                autofillHints: const [AutofillHints.familyName],
                                validator: (v) =>
                                    Validators.name(v, field: 'Le nom'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email',
                          hint: 'prenom.nom@exemple.tn',
                          icon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 26),
                        const _SectionTitle('Parcours'),
                        DropdownButtonFormField<String>(
                          initialValue: _program,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            hintText: 'Choisissez votre filière',
                            prefixIcon: Icon(Icons.school_outlined, size: 20),
                          ),
                          items: AppConstants.programs
                              .map(
                                (p) =>
                                    DropdownMenuItem(value: p, child: Text(p)),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _program = value),
                          validator: (v) =>
                              v == null ? 'Choisissez une filière' : null,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          "Niveau d'études",
                          style: AppTextStyles.subtitle.copyWith(
                            fontSize: 13,
                            color: colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _LevelSelector(
                          value: _level,
                          onChanged: (level) => setState(() => _level = level),
                        ),
                        const SizedBox(height: 26),
                        const _SectionTitle('Sécurité'),
                        PasswordField(
                          controller: _passwordController,
                          validator: Validators.password,
                          // onChanged + setState : la barre de robustesse
                          // se met à jour à chaque caractère tapé.
                          onChanged: (v) => setState(() => _password = v),
                        ),
                        PasswordStrengthBar(password: _password),
                        const SizedBox(height: 18),
                        PasswordField(
                          controller: _confirmController,
                          label: 'Confirmer le mot de passe',
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.confirmPassword(
                            v,
                            _passwordController.text,
                          ),
                          onFieldSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: 14),
                        _TermsField(
                          value: _acceptedTerms,
                          onChanged: (v) => setState(() => _acceptedTerms = v),
                          onReadTerms: _showTerms,
                        ),
                        const SizedBox(height: 16),
                        ErrorBanner(
                          message: _error,
                          onClose: () => setState(() => _error = null),
                        ),
                        CustomButton(
                          label: 'Créer mon compte',
                          icon: Icons.check_rounded,
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text("J'ai déjà un compte"),
                        ),
                      ],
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

/// Titre de section du formulaire.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: AppColors.secondary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

/// Choix du niveau avec des RadioListTile, disposés en grille 2 × 2.
///
/// Depuis Flutter 3.35, la valeur sélectionnée et le callback sont portés
/// par un `RadioGroup` parent au lieu d'être répétés sur chaque bouton.
class _LevelSelector extends StatelessWidget {
  const _LevelSelector({required this.value, required this.onChanged});

  final StudyLevel value;
  final ValueChanged<StudyLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    const List<StudyLevel> levels = StudyLevel.values;
    final ColorScheme colors = Theme.of(context).colorScheme;

    Widget tile(StudyLevel level) {
      final bool selected = level == value;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: RadioListTile<StudyLevel>(
            value: level,
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              level.code,
              style: AppTextStyles.subtitle.copyWith(color: colors.onSurface),
            ),
            tileColor: colors.surface,
            selectedTileColor: AppColors.secondary.withValues(alpha: 0.08),
            selected: selected,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: selected ? AppColors.secondary : AppColors.border,
              ),
            ),
          ),
        ),
      );
    }

    return RadioGroup<StudyLevel>(
      groupValue: value,
      onChanged: (level) {
        if (level != null) onChanged(level);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [tile(levels[0]), tile(levels[1])]),
          Row(children: [tile(levels[2]), tile(levels[3])]),
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 4),
            child: Text(value.label, style: AppTextStyles.caption),
          ),
        ],
      ),
    );
  }
}

/// Case « J'accepte les conditions », intégrée au Form via `FormField<bool>`
/// pour que son erreur s'affiche comme celle des autres champs.
class _TermsField extends StatelessWidget {
  const _TermsField({
    required this.value,
    required this.onChanged,
    required this.onReadTerms,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback onReadTerms;

  @override
  Widget build(BuildContext context) {
    return FormField<bool>(
      // La clé liée à `value` recrée le champ quand la case est cochée
      // depuis la boîte de dialogue, afin que son état reste synchronisé.
      key: ValueKey(value),
      initialValue: value,
      validator: (v) => v == true ? null : 'Vous devez accepter les conditions',
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: value,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                "J'accepte les conditions d'utilisation",
                style: AppTextStyles.body.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              subtitle: Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                  ),
                  onPressed: onReadTerms,
                  child: const Text('Lire les conditions'),
                ),
              ),
              onChanged: (checked) {
                final bool v = checked ?? false;
                field.didChange(v);
                onChanged(v);
              },
            ),
            if (field.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  field.errorText!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
          ],
        );
      },
    );
  }
}
