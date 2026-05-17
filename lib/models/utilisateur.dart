enum RoleUtilisateur { joueur, admin }

class Utilisateur {
  final int? id;
  final String nom;
  final String email;
  final String motDePasseHash;
  final RoleUtilisateur role;
  final DateTime dateInscription;

  Utilisateur({
    this.id,
    required this.nom,
    required this.email,
    required this.motDePasseHash,
    required this.role,
    required this.dateInscription,
  });

  bool get estAdmin => role == RoleUtilisateur.admin;

  Map<String, dynamic> versMap() => {
        'id': id,
        'nom': nom,
        'email': email,
        'mot_de_passe': motDePasseHash,
        'role': role.name,
        'date_inscription': dateInscription.toIso8601String(),
      };

  factory Utilisateur.depuisMap(Map<String, dynamic> m) => Utilisateur(
        id: m['id'] as int?,
        nom: m['nom'] as String,
        email: m['email'] as String,
        motDePasseHash: m['mot_de_passe'] as String,
        role: RoleUtilisateur.values
            .firstWhere((r) => r.name == m['role'] as String),
        dateInscription: DateTime.parse(m['date_inscription'] as String),
      );
}
