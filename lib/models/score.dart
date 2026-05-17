class Score {
  final int? id;
  final int utilisateurId;
  final int points;
  final int questionsRepondues;
  final String niveauAtteint;
  final DateTime date;

  Score({
    this.id,
    required this.utilisateurId,
    required this.points,
    required this.questionsRepondues,
    required this.niveauAtteint,
    required this.date,
  });

  Map<String, dynamic> versMap() => {
        'id': id,
        'utilisateur_id': utilisateurId,
        'points': points,
        'questions_repondues': questionsRepondues,
        'niveau_atteint': niveauAtteint,
        'date': date.toIso8601String(),
      };

  factory Score.depuisMap(Map<String, dynamic> m) => Score(
        id: m['id'] as int?,
        utilisateurId: m['utilisateur_id'] as int,
        points: m['points'] as int,
        questionsRepondues: m['questions_repondues'] as int,
        niveauAtteint: m['niveau_atteint'] as String,
        date: DateTime.parse(m['date'] as String),
      );
}
