import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/services/mot_de_passe.dart';

String hex(List<int> octets) =>
    octets.map((o) => o.toRadixString(16).padLeft(2, '0')).join();

void main() {
  group('PBKDF2 - vecteurs officiels de la RFC 7914', () {
    test('passwd / salt / 1 itération', () {
      final cle = MotDePasse.pbkdf2(
          utf8.encode('passwd'), utf8.encode('salt'), 1, 64);
      expect(
          hex(cle),
          '55ac046e56e3089fec1691c22544b605f94185216dde0465e68b9d57c20dacbc'
          '49ca9cccf179b645991664b39d77ef317c71b845b1e30bd509112041d3a19783');
    });

    test('Password / NaCl / 80 000 itérations', () {
      final cle = MotDePasse.pbkdf2(
          utf8.encode('Password'), utf8.encode('NaCl'), 80000, 64);
      expect(
          hex(cle),
          '4ddcd8f60b98be21830cee5ef22701f9641a4418d04c0414aeff08876b34ab56'
          'a1d425a1225833549adb841b51c9b3176a272bdebba1d078478f62b397f33c8d');
    });
  });

  group('MotDePasse - hachage et vérification', () {
    // Peu d'itérations ici pour que les tests restent rapides ;
    // l'application utilise MotDePasse.iterationsParDefaut.
    const iterations = 1000;

    test('Le bon mot de passe est accepté, un autre est refusé', () {
      final stocke = MotDePasse.hacher('secret123', iterations: iterations);
      expect(MotDePasse.verifier('secret123', stocke), isTrue);
      expect(MotDePasse.verifier('secret124', stocke), isFalse);
      expect(MotDePasse.verifier('', stocke), isFalse);
    });

    test('Le même mot de passe donne deux hachés différents (sel aléatoire)',
        () {
      final a = MotDePasse.hacher('admin123', iterations: iterations);
      final b = MotDePasse.hacher('admin123', iterations: iterations);
      expect(a, isNot(equals(b)));
      expect(MotDePasse.verifier('admin123', a), isTrue);
      expect(MotDePasse.verifier('admin123', b), isTrue);
    });

    test('Le haché stocké indique sa méthode et ne contient pas le mot de passe',
        () {
      final stocke = MotDePasse.hacher('admin123', iterations: iterations);
      expect(stocke, startsWith('pbkdf2_sha256\$1000\$'));
      expect(stocke.split('\$'), hasLength(4));
      expect(stocke.contains('admin123'), isFalse);
    });

    test('Par défaut, le haché utilise la recommandation OWASP', () {
      final stocke = MotDePasse.hacher('admin123');
      expect(stocke, startsWith('pbkdf2_sha256\$600000\$'));
      expect(MotDePasse.doitEtreRehache(stocke), isFalse);
      expect(MotDePasse.verifier('admin123', stocke), isTrue);
    });

    test('Un haché abîmé ou inconnu est refusé, sans planter', () {
      for (final stocke in [
        '',
        'nimporte quoi',
        'pbkdf2_sha256\$abc\$xx\$yy',
        'pbkdf2_sha256\$0\$AAAA\$AAAA',
        'md5\$1000\$AAAA\$AAAA',
        'pbkdf2_sha256\$1000\$%%%\$%%%',
      ]) {
        expect(MotDePasse.verifier('admin123', stocke), isFalse,
            reason: stocke);
      }
    });
  });

  group('MotDePasse - migration depuis l\'ancien SHA-256 sans sel', () {
    final ancien = sha256.convert(utf8.encode('admin123')).toString();

    test('Un compte créé avant la migration peut encore se connecter', () {
      expect(MotDePasse.estAncienFormat(ancien), isTrue);
      expect(MotDePasse.verifier('admin123', ancien), isTrue);
      expect(MotDePasse.verifier('admin124', ancien), isFalse);
    });

    test('L\'ancien format et un nombre d\'itérations trop faible sont à recalculer',
        () {
      expect(MotDePasse.doitEtreRehache(ancien), isTrue);
      expect(
          MotDePasse.doitEtreRehache(
              MotDePasse.hacher('admin123', iterations: 1000)),
          isTrue);
    });
  });
}
