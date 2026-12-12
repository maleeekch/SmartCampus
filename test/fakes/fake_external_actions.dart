import 'package:smart_campus/services/external_actions.dart';

/// Faux [ExternalActions] : enregistre les appels au lieu d'ouvrir un
/// navigateur ou la feuille de partage (inutilisables dans `flutter test`).
class FakeExternalActions implements ExternalActions {
  final List<Uri> opened = [];
  final List<String> shared = [];

  /// Valeur renvoyée par [openUrl] (false = simule un échec).
  bool openResult = true;

  @override
  Future<bool> openUrl(Uri uri) async {
    opened.add(uri);
    return openResult;
  }

  @override
  Future<void> share(String text, {String? subject}) async {
    shared.add(text);
  }
}
