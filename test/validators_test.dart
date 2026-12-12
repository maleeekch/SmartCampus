import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('refuse un champ vide', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
    });

    test('refuse un email mal formé', () {
      expect(Validators.email('malek'), 'Adresse email invalide');
      expect(Validators.email('malek@'), 'Adresse email invalide');
      expect(Validators.email('malek@escs'), 'Adresse email invalide');
    });

    test('accepte un email valide (espaces ignorés)', () {
      expect(Validators.email('malek.chouat@escs.tn'), isNull);
      expect(Validators.email('  malek@exemple.com  '), isNull);
    });
  });

  group('Validators.password', () {
    test('exige 8 caractères, une lettre et un chiffre', () {
      expect(Validators.password('abc1'), 'Au moins 8 caractères');
      expect(Validators.password('12345678'), 'Au moins une lettre');
      expect(Validators.password('abcdefgh'), 'Au moins un chiffre');
      expect(Validators.password('campus2026'), isNull);
    });

    test('confirmation identique', () {
      expect(Validators.confirmPassword('a', 'b'), isNotNull);
      expect(Validators.confirmPassword('campus2026', 'campus2026'), isNull);
    });

    test('score de robustesse de 0 à 4', () {
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('campus2026'), 2);
      expect(Validators.passwordStrength('Campus2026!'), 4);
    });
  });

  group('Validators.name', () {
    test('accepte accents, espaces et traits d\'union', () {
      expect(Validators.name('Élyès'), isNull);
      expect(Validators.name('Ben Ali'), isNull);
      expect(Validators.name('Abd-el-Melek'), isNull);
    });

    test('refuse chiffres et noms trop courts', () {
      expect(Validators.name('M'), isNotNull);
      expect(Validators.name('Malek2'), isNotNull);
    });
  });
}
