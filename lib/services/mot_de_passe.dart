import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Hachage des mots de passe avec PBKDF2-HMAC-SHA256 (RFC 8018).
///
/// Un haché de mot de passe doit être lent exprès : chaque essai d'un
/// attaquant coûte [iterationsParDefaut] calculs de HMAC. Le sel, tiré au
/// hasard pour chaque mot de passe, rend deux hachés différents même quand
/// deux utilisateurs choisissent le même mot de passe.
///
/// Format stocké : `pbkdf2_sha256$<itérations>$<sel base64>$<haché base64>`.
class MotDePasse {
  MotDePasse._();

  static const String _algorithme = 'pbkdf2_sha256';

  /// Recommandation OWASP pour PBKDF2-HMAC-SHA256.
  static const int iterationsParDefaut = 600000;

  /// Dans le navigateur, le calcul est beaucoup plus lent et les comptes ne
  /// vivent qu'en mémoire, le temps de la session : on y réduit le coût.
  static const int iterationsWeb = 100000;

  static const int _tailleSel = 16;
  static const int _tailleCle = 32;

  static final Random _aleatoire = Random.secure();

  /// Hache [motDePasse] avec un sel aléatoire neuf.
  static String hacher(String motDePasse,
      {int iterations = iterationsParDefaut}) {
    final sel = Uint8List.fromList(
        List<int>.generate(_tailleSel, (_) => _aleatoire.nextInt(256)));
    final cle = pbkdf2(utf8.encode(motDePasse), sel, iterations, _tailleCle);
    return '$_algorithme\$$iterations\$${base64Encode(sel)}\$${base64Encode(cle)}';
  }

  /// Vrai si [motDePasse] correspond au haché [stocke].
  ///
  /// Accepte aussi l'ancien format (SHA-256 hexadécimal sans sel) pour que
  /// les comptes créés avant la migration puissent encore se connecter.
  static bool verifier(String motDePasse, String stocke) {
    if (estAncienFormat(stocke)) {
      final ancien = sha256.convert(utf8.encode(motDePasse)).toString();
      return _egauxTempsConstant(utf8.encode(ancien), utf8.encode(stocke));
    }
    final parties = stocke.split('\$');
    if (parties.length != 4 || parties[0] != _algorithme) return false;
    final iterations = int.tryParse(parties[1]);
    if (iterations == null || iterations < 1) return false;
    try {
      final sel = base64Decode(parties[2]);
      final attendu = base64Decode(parties[3]);
      final calcule =
          pbkdf2(utf8.encode(motDePasse), sel, iterations, attendu.length);
      return _egauxTempsConstant(calcule, attendu);
    } on FormatException {
      return false;
    }
  }

  /// Vrai si [stocke] doit être recalculé : ancien format, ou moins
  /// d'itérations que la recommandation actuelle.
  static bool doitEtreRehache(String stocke,
      {int iterationsMinimum = iterationsParDefaut}) {
    if (estAncienFormat(stocke)) return true;
    final parties = stocke.split('\$');
    final iterations = parties.length == 4 ? int.tryParse(parties[1]) : null;
    return iterations == null || iterations < iterationsMinimum;
  }

  /// L'ancien format : 64 caractères hexadécimaux (SHA-256 sans sel).
  static bool estAncienFormat(String stocke) =>
      RegExp(r'^[0-9a-f]{64}$').hasMatch(stocke);

  /// PBKDF2 avec HMAC-SHA256 comme fonction pseudo-aléatoire (RFC 8018, §5.2).
  static Uint8List pbkdf2(
      List<int> motDePasse, List<int> sel, int iterations, int longueur) {
    final hmac = Hmac(sha256, motDePasse);
    final resultat = BytesBuilder();
    var bloc = 1;
    while (resultat.length < longueur) {
      // U1 = HMAC(mot de passe, sel || numéro du bloc sur 4 octets)
      final numero = [
        (bloc >> 24) & 0xff,
        (bloc >> 16) & 0xff,
        (bloc >> 8) & 0xff,
        bloc & 0xff,
      ];
      var u = hmac.convert([...sel, ...numero]).bytes;
      final t = Uint8List.fromList(u);
      // T = U1 xor U2 xor … xor Uc, avec Ui = HMAC(mot de passe, Ui-1)
      for (var i = 1; i < iterations; i++) {
        u = hmac.convert(u).bytes;
        for (var j = 0; j < t.length; j++) {
          t[j] ^= u[j];
        }
      }
      resultat.add(t);
      bloc++;
    }
    return Uint8List.fromList(resultat.toBytes().sublist(0, longueur));
  }

  /// Compare sans s'arrêter à la première différence, pour que le temps de
  /// réponse ne révèle pas combien d'octets sont justes.
  static bool _egauxTempsConstant(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }
}
