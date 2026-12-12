import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';
import '../utils/constants.dart';

/// Logo SmartCampus (image PNG) avec, optionnellement, le nom de l'app.
///
/// StatelessWidget : il n'a aucun état propre, il affiche simplement ce
/// qu'on lui passe en paramètres.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 72,
    this.showName = false,
    this.nameColor,
  });

  final double size;
  final bool showName;
  final Color? nameColor;

  @override
  Widget build(BuildContext context) {
    final Widget image = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.23),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'Logo ${AppConstants.appName}',
      ),
    );

    if (!showName) return image;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        image,
        const SizedBox(width: 12),
        Text(
          AppConstants.appName,
          style: AppTextStyles.title.copyWith(
            fontSize: size * 0.38,
            color: nameColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
