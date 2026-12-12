import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Actions qui sortent de l'application : ouvrir un lien dans le navigateur
/// et partager un texte avec une autre application.
///
/// Les écrans dépendent de cette **interface**, pas des plugins : dans
/// `flutter test`, les plugins natifs (url_launcher, share_plus) ne sont pas
/// disponibles, on injecte donc une version factice.
abstract class ExternalActions {
  /// Ouvre [uri] dans le navigateur. `false` si rien n'a pu l'ouvrir.
  Future<bool> openUrl(Uri uri);

  /// Ouvre la feuille de partage d'Android avec [text].
  Future<void> share(String text, {String? subject});
}

/// Version réelle, basée sur `url_launcher` et `share_plus`.
class PluginExternalActions implements ExternalActions {
  const PluginExternalActions();

  @override
  Future<bool> openUrl(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  @override
  Future<void> share(String text, {String? subject}) =>
      Share.share(text, subject: subject);
}
