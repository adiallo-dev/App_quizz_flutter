import 'dart:math';
import '../models/question.dart';
import 'base_donnees.dart';

class QuizService {
  final Random _random = Random();
  final List<Question> _dejaPosees = [];
  final List<Question> _toutesLesQuestions = [];

  Difficulte _difficulteActuelle = Difficulte.facile;
  Difficulte _difficulteMaxAutorisee = Difficulte.difficile;
  int _score = 0;
  int _bonnesReponsesConsecutives = 0;

  int get score => _score;
  Difficulte get difficulteActuelle => _difficulteActuelle;
  int get nombreQuestionsPosees => _dejaPosees.length;

  /// Charge les questions d'une catégorie depuis SQLite.
  /// Si [categorieId] est null → toutes les catégories confondues.
  Future<void> charger({
    int? categorieId,
    Difficulte niveauDepart = Difficulte.facile,
    Difficulte plafond = Difficulte.difficile,
  }) async {
    final questions = categorieId == null
        ? await BaseDonnees.instance.toutesLesQuestions()
        : await BaseDonnees.instance.questionsParCategorieId(categorieId);
    chargerAvecQuestions(
      questions,
      niveauDepart: niveauDepart,
      plafond: plafond,
    );
  }

  /// Variante testable : injecte directement les questions.
  void chargerAvecQuestions(
    List<Question> questions, {
    Difficulte niveauDepart = Difficulte.facile,
    Difficulte plafond = Difficulte.difficile,
  }) {
    _toutesLesQuestions
      ..clear()
      ..addAll(questions);
    _difficulteMaxAutorisee = plafond;
    _difficulteActuelle = niveauDepart;
    _dejaPosees.clear();
    _score = 0;
    _bonnesReponsesConsecutives = 0;
  }

  Question? prochaineQuestion() {
    final disponibles = _toutesLesQuestions
        .where((q) =>
            q.difficulte == _difficulteActuelle &&
            !_dejaPosees.any((d) => d.id == q.id))
        .toList();

    if (disponibles.isEmpty) return null;

    final question = disponibles[_random.nextInt(disponibles.length)];
    _dejaPosees.add(question);
    return question;
  }

  bool repondre(Question question, int indexChoisi) {
    final correcte = question.estCorrecte(indexChoisi);
    if (correcte) {
      _score += _pointsParDifficulte(question.difficulte);
      _bonnesReponsesConsecutives++;
      _verifierMonteeDeNiveau();
    } else {
      _bonnesReponsesConsecutives = 0;
    }
    return correcte;
  }

  int _pointsParDifficulte(Difficulte d) {
    switch (d) {
      case Difficulte.facile:
        return 10;
      case Difficulte.moyen:
        return 20;
      case Difficulte.difficile:
        return 30;
    }
  }

  void _verifierMonteeDeNiveau() {
    if (_bonnesReponsesConsecutives < 2) return;

    if (_difficulteActuelle == Difficulte.facile &&
        _difficulteMaxAutorisee.index >= Difficulte.moyen.index) {
      _difficulteActuelle = Difficulte.moyen;
      _bonnesReponsesConsecutives = 0;
    } else if (_difficulteActuelle == Difficulte.moyen &&
        _difficulteMaxAutorisee.index >= Difficulte.difficile.index) {
      _difficulteActuelle = Difficulte.difficile;
      _bonnesReponsesConsecutives = 0;
    }
  }
}
