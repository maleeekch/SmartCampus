import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/validators.dart';

/// Indicateur visuel de robustesse du mot de passe (4 segments).
///
/// Il est reconstruit à chaque frappe grâce au `onChanged` du champ mot de
/// passe, qui appelle setState dans l'écran d'inscription.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.password});

  final String password;

  static const List<String> _labels = [
    'Très faible',
    'Faible',
    'Moyen',
    'Bon',
    'Excellent',
  ];

  static const List<Color> _colors = [
    AppColors.error,
    AppColors.error,
    AppColors.warning,
    AppColors.secondary,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final int score = Validators.passwordStrength(password);
    final Color color = _colors[score];

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4, right: 4),
      child: Row(
        children: [
          for (int i = 0; i < 4; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: 5,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  color: i < score ? color : AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          const SizedBox(width: 6),
          Text(
            _labels[score],
            style: AppTextStyles.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
