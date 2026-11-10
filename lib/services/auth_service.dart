import 'package:flutter/foundation.dart';

import '../models/utilisateur.dart';
import 'base_donnees.dart';
import 'mot_de_passe.dart';

/// PBKDF2 est lent exprès : on le calcule hors du fil de l'interface pour
/// qu'elle ne gèle pas pendant la connexion ou l'inscription.
/// [compute] exige une fonction de premier niveau avec un seul argument.
String _hacherHorsInterface(Map<String, Object> a) => MotDePasse.hacher(
    a['motDePasse'] as String,
    iterations: a['iterations'] as int);

bool _verifierHorsInterface(Map<String, String> a) =>
    MotDePasse.verifier(a['motDePasse']!, a['stocke']!);

/// Singleton qui maintient l'utilisateur connecté en mémoire.
/// Pour un TP : pas de token persistant — la session se perd au redémarrage.
class AuthService {
  static final AuthService instance = AuthService._interne();
  AuthService._interne();

  Utilisateur? _utilisateurCourant;

  Utilisateur? get utilisateurCourant => _utilisateurCourant;
  bool get estConnecte => _utilisateurCourant != null;
  bool get estAdmin => _utilisateurCourant?.estAdmin ?? false;

  static const int longueurMinimum = 8;

  /// Le même message dans les deux cas, pour ne pas révéler si un email a
  /// un compte.
  static const String messageIdentifiantsIncorrects =
      'Email ou mot de passe incorrect';

  static int get _iterations =>
      kIsWeb ? MotDePasse.iterationsWeb : MotDePasse.iterationsParDefaut;

  Future<String> _hacher(String motDePasse) => compute(
      _hacherHorsInterface,
      <String, Object>{'motDePasse': motDePasse, 'iterations': _iterations});

  Future<bool> _verifier(String motDePasse, String stocke) => compute(
      _verifierHorsInterface,
      <String, String>{'motDePasse': motDePasse, 'stocke': stocke});

  static final RegExp _regexEmail =
      RegExp(r'^[\w.+-]+@[a-zA-Z\d-]+(\.[a-zA-Z]{2,})+$');

  /// Retourne null si succès, sinon message d'erreur.
  Future<String?> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String confirmation,
  }) async {
    if (nom.trim().isEmpty || email.trim().isEmpty || motDePasse.isEmpty) {
      return 'Tous les champs sont requis';
    }
    if (!_regexEmail.hasMatch(email.trim())) {
      return 'Email invalide (ex: nom@domaine.com)';
    }
    if (motDePasse.length < longueurMinimum) {
      return 'Mot de passe trop court (min $longueurMinimum caractères)';
    }
    if (motDePasse != confirmation) {
      return 'Les mots de passe ne correspondent pas';
    }
    final existant = await BaseDonnees.instance.chercherParEmail(email);
    if (existant != null) return 'Cet email est déjà utilisé';

    final u = Utilisateur(
      nom: nom.trim(),
      email: email.trim().toLowerCase(),
      motDePasseHash: await _hacher(motDePasse),
      role: RoleUtilisateur.joueur,
      dateInscription: DateTime.now(),
    );
    final id = await BaseDonnees.instance.inscrire(u);
    _utilisateurCourant = Utilisateur(
      id: id,
      nom: u.nom,
      email: u.email,
      motDePasseHash: u.motDePasseHash,
      role: u.role,
      dateInscription: u.dateInscription,
    );
    return null;
  }

  /// Retourne null si succès, sinon message d'erreur.
  Future<String?> connecter(String email, String motDePasse) async {
    final u = await BaseDonnees.instance.chercherParEmail(email.trim().toLowerCase());
    if (u == null || !await _verifier(motDePasse, u.motDePasseHash)) {
      return messageIdentifiantsIncorrects;
    }
    // Ancien SHA-256 sans sel, ou coût devenu insuffisant : on recalcule le
    // haché maintenant que l'on connaît le mot de passe.
    if (u.id != null &&
        MotDePasse.doitEtreRehache(u.motDePasseHash,
            iterationsMinimum: _iterations)) {
      final nouveau = await _hacher(motDePasse);
      await BaseDonnees.instance.mettreAJourMotDePasse(u.id!, nouveau);
      _utilisateurCourant = Utilisateur(
        id: u.id,
        nom: u.nom,
        email: u.email,
        motDePasseHash: nouveau,
        role: u.role,
        dateInscription: u.dateInscription,
      );
      return null;
    }
    _utilisateurCourant = u;
    return null;
  }

  void deconnecter() {
    _utilisateurCourant = null;
  }
}
