import 'package:flutter/material.dart';

class Categorie {
  final int? id;
  final String nom;
  final String iconeNom; // nom de l'icône MaterialIcons (sérialisable)
  final int couleurHex;

  Categorie({
    this.id,
    required this.nom,
    required this.iconeNom,
    required this.couleurHex,
  });

  Color get couleur => Color(couleurHex);

  /// Mapping nom → IconData (centralisé pour la sérialisation SQLite).
  IconData get icone {
    switch (iconeNom) {
      case 'flutter':
        return Icons.flutter_dash;
      case 'java':
        return Icons.coffee;
      case 'web':
        return Icons.language;
      case 'sport':
        return Icons.sports_soccer;
      case 'cinema':
        return Icons.movie;
      case 'histoire':
        return Icons.account_balance;
      case 'geo':
        return Icons.public;
      case 'sciences':
        return Icons.science;
      case 'maths':
        return Icons.calculate;
      case 'culture':
        return Icons.menu_book;
      default:
        return Icons.category;
    }
  }

  Map<String, dynamic> versMap() => {
        'id': id,
        'nom': nom,
        'icone_nom': iconeNom,
        'couleur_hex': couleurHex,
      };

  factory Categorie.depuisMap(Map<String, dynamic> m) => Categorie(
        id: m['id'] as int?,
        nom: m['nom'] as String,
        iconeNom: m['icone_nom'] as String,
        couleurHex: m['couleur_hex'] as int,
      );
}

/// Liste de seed initiale (insérée à la création de la base).
const List<Map<String, dynamic>> categoriesInitiales = [
  {'nom': 'Flutter', 'icone': 'flutter', 'couleur': 0xFF02569B},
  {'nom': 'Java', 'icone': 'java', 'couleur': 0xFFE76F00},
  {'nom': 'Web', 'icone': 'web', 'couleur': 0xFFF7DF1E},
  {'nom': 'Sport', 'icone': 'sport', 'couleur': 0xFF00B894},
  {'nom': 'Cinéma', 'icone': 'cinema', 'couleur': 0xFFE17055},
  {'nom': 'Histoire', 'icone': 'histoire', 'couleur': 0xFF8B4513},
  {'nom': 'Géographie', 'icone': 'geo', 'couleur': 0xFF0984E3},
  {'nom': 'Sciences', 'icone': 'sciences', 'couleur': 0xFF6C5CE7},
  {'nom': 'Mathématiques', 'icone': 'maths', 'couleur': 0xFFD63031},
  {'nom': 'Culture', 'icone': 'culture', 'couleur': 0xFFFDCB6E},
];
