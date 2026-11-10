import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/models/utilisateur.dart';
import 'package:quiz_app/services/auth_service.dart';
import 'package:quiz_app/services/base_donnees.dart';
import 'package:quiz_app/services/mot_de_passe.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Parcours complet sur une vraie base SQLite, comme dans l'application.
void main() {
  final auth = AuthService.instance;

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    // Base neuve dans un dossier temporaire : le test ne touche jamais à la
    // base réelle de l'application. Le compte admin de démo y est recréé.
    final dossier = Directory.systemTemp.createTempSync('quiz_test_');
    await databaseFactory.setDatabasesPath(dossier.path);
    addTearDown(() => dossier.deleteSync(recursive: true));
  });

  tearDown(auth.deconnecter);

  test('Le compte admin de démo est stocké en PBKDF2, jamais en clair', () async {
    final admin =
        await BaseDonnees.instance.chercherParEmail(BaseDonnees.emailAdminDemo);
    expect(admin, isNotNull);
    expect(admin!.motDePasseHash, startsWith('pbkdf2_sha256\$600000\$'));
    expect(await auth.connecter(BaseDonnees.emailAdminDemo,
        BaseDonnees.motDePasseAdminDemo), isNull);
    expect(auth.estAdmin, isTrue);
  });

  test('Inscription : un mot de passe de moins de 8 caractères est refusé',
      () async {
    final erreur = await auth.inscrire(
        nom: 'Awa',
        email: 'awa@exemple.com',
        motDePasse: 'court12',
        confirmation: 'court12');
    expect(erreur, contains('8 caractères'));
  });

  test('Inscription puis connexion avec le bon mot de passe', () async {
    expect(
        await auth.inscrire(
            nom: 'Awa',
            email: 'awa@exemple.com',
            motDePasse: 'motdepasse',
            confirmation: 'motdepasse'),
        isNull);
    auth.deconnecter();
    expect(await auth.connecter('awa@exemple.com', 'motdepasse'), isNull);
    expect(auth.utilisateurCourant!.email, 'awa@exemple.com');
  });

  test('Même message pour un email inconnu et pour un mauvais mot de passe',
      () async {
    final inconnu = await auth.connecter('personne@exemple.com', 'motdepasse');
    final mauvais = await auth.connecter('awa@exemple.com', 'mauvais-mdp');
    expect(inconnu, AuthService.messageIdentifiantsIncorrects);
    expect(mauvais, AuthService.messageIdentifiantsIncorrects);
    expect(auth.estConnecte, isFalse);
  });

  test('Un ancien compte en SHA-256 se connecte et passe en PBKDF2', () async {
    final ancien = sha256.convert(utf8.encode('ancienmdp')).toString();
    final id = await BaseDonnees.instance.inscrire(Utilisateur(
      nom: 'Ancien',
      email: 'ancien@exemple.com',
      motDePasseHash: ancien,
      role: RoleUtilisateur.joueur,
      dateInscription: DateTime.now(),
    ));
    expect(id, greaterThan(0));

    expect(await auth.connecter('ancien@exemple.com', 'ancienmdp'), isNull);

    final apres =
        await BaseDonnees.instance.chercherParEmail('ancien@exemple.com');
    expect(apres!.motDePasseHash, startsWith('pbkdf2_sha256\$'));
    expect(MotDePasse.doitEtreRehache(apres.motDePasseHash), isFalse);

    auth.deconnecter();
    expect(await auth.connecter('ancien@exemple.com', 'ancienmdp'), isNull);
    expect(await auth.connecter('ancien@exemple.com', 'mauvais'),
        AuthService.messageIdentifiantsIncorrects);
  });
}
