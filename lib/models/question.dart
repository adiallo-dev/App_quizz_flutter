import 'dart:convert';

enum Difficulte { facile, moyen, difficile }

class Question {
  final int? id;
  final int? categorieId;
  final String enonce;
  final List<String> options;
  final int indexBonneReponse;
  final Difficulte difficulte;

  const Question({
    this.id,
    this.categorieId,
    required this.enonce,
    required this.options,
    required this.indexBonneReponse,
    required this.difficulte,
  });

  bool estCorrecte(int indexChoisi) => indexChoisi == indexBonneReponse;

  Map<String, dynamic> versMap() => {
        'id': id,
        'categorie_id': categorieId,
        'enonce': enonce,
        'options': jsonEncode(options),
        'index_bonne_reponse': indexBonneReponse,
        'difficulte': difficulte.name,
      };

  factory Question.depuisMap(Map<String, dynamic> m) => Question(
        id: m['id'] as int?,
        categorieId: m['categorie_id'] as int?,
        enonce: m['enonce'] as String,
        options:
            (jsonDecode(m['options'] as String) as List).cast<String>(),
        indexBonneReponse: m['index_bonne_reponse'] as int,
        difficulte: Difficulte.values
            .firstWhere((d) => d.name == m['difficulte'] as String),
      );

  Question copierAvec({
    int? categorieId,
    String? enonce,
    List<String>? options,
    int? indexBonneReponse,
    Difficulte? difficulte,
  }) =>
      Question(
        id: id,
        categorieId: categorieId ?? this.categorieId,
        enonce: enonce ?? this.enonce,
        options: options ?? this.options,
        indexBonneReponse: indexBonneReponse ?? this.indexBonneReponse,
        difficulte: difficulte ?? this.difficulte,
      );
}
