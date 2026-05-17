import '../models/utilisateur.dart';
import 'base_donnees.dart';

/// Singleton qui maintient l'utilisateur connecté en mémoire.
/// Pour un TP : pas de token persistant — la session se perd au redémarrage.
class AuthService {
  static final AuthService instance = AuthService._interne();
  AuthService._interne();

  Utilisateur? _utilisateurCourant;

  Utilisateur? get utilisateurCourant => _utilisateurCourant;
  bool get estConnecte => _utilisateurCourant != null;
  bool get estAdmin => _utilisateurCourant?.estAdmin ?? false;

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
    if (motDePasse.length < 4) {
      return 'Mot de passe trop court (min 4 caractères)';
    }
    if (motDePasse != confirmation) {
      return 'Les mots de passe ne correspondent pas';
    }
    final existant = await BaseDonnees.instance.chercherParEmail(email);
    if (existant != null) return 'Cet email est déjà utilisé';

    final u = Utilisateur(
      nom: nom.trim(),
      email: email.trim().toLowerCase(),
      motDePasseHash: BaseDonnees.hacher(motDePasse),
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
    if (u == null) return 'Aucun compte avec cet email';
    if (u.motDePasseHash != BaseDonnees.hacher(motDePasse)) {
      return 'Mot de passe incorrect';
    }
    _utilisateurCourant = u;
    return null;
  }

  void deconnecter() {
    _utilisateurCourant = null;
  }
}
