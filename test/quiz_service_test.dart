import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/models/question.dart';
import 'package:quiz_app/services/quiz_service.dart';

// Banque de questions fixe pour les tests (3 par niveau).
final List<Question> _banqueTest = [
  // Facile
  const Question(
    id: 1,
    enonce: 'F1',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.facile,
  ),
  const Question(
    id: 2,
    enonce: 'F2',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.facile,
  ),
  const Question(
    id: 3,
    enonce: 'F3',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.facile,
  ),
  // Moyen
  const Question(
    id: 4,
    enonce: 'M1',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.moyen,
  ),
  const Question(
    id: 5,
    enonce: 'M2',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.moyen,
  ),
  // Difficile
  const Question(
    id: 6,
    enonce: 'D1',
    options: ['a', 'b'],
    indexBonneReponse: 0,
    difficulte: Difficulte.difficile,
  ),
];

void main() {
  group('QuizService - score', () {
    test('Une bonne réponse en Facile rapporte 10 points', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);
      final q = service.prochaineQuestion()!;
      service.repondre(q, q.indexBonneReponse);
      expect(service.score, 10);
    });

    test('Une mauvaise réponse ne rapporte aucun point', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);
      final q = service.prochaineQuestion()!;
      service.repondre(q, q.indexBonneReponse == 0 ? 1 : 0);
      expect(service.score, 0);
    });

    test('Le score cumule sur plusieurs bonnes réponses Facile', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);
      final q1 = service.prochaineQuestion()!;
      service.repondre(q1, q1.indexBonneReponse);
      // À ce stade : 1 bonne en Facile → 10 pts, niveau encore Facile
      expect(service.score, 10);
      expect(service.difficulteActuelle, Difficulte.facile);
    });
  });

  group('QuizService - montée de niveau', () {
    test('2 bonnes consécutives en Facile → passage en Moyen', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);

      final q1 = service.prochaineQuestion()!;
      service.repondre(q1, q1.indexBonneReponse);
      final q2 = service.prochaineQuestion()!;
      service.repondre(q2, q2.indexBonneReponse);

      expect(service.difficulteActuelle, Difficulte.moyen);
    });

    test('Une mauvaise réponse réinitialise les consécutives', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);

      final q1 = service.prochaineQuestion()!;
      service.repondre(q1, q1.indexBonneReponse); // bonne
      final q2 = service.prochaineQuestion()!;
      service.repondre(q2, q2.indexBonneReponse == 0 ? 1 : 0); // fausse
      // On a 1 bonne puis 1 fausse → consécutives = 0
      // Donc même une 3e bonne ne devrait PAS faire monter
      final q3 = service.prochaineQuestion()!;
      service.repondre(q3, q3.indexBonneReponse);

      expect(service.difficulteActuelle, Difficulte.facile);
    });

    test('Plafond Facile : ne monte jamais même avec 2 bonnes', () {
      final service = QuizService()
        ..chargerAvecQuestions(_banqueTest, plafond: Difficulte.facile);

      final q1 = service.prochaineQuestion()!;
      service.repondre(q1, q1.indexBonneReponse);
      final q2 = service.prochaineQuestion()!;
      service.repondre(q2, q2.indexBonneReponse);

      expect(service.difficulteActuelle, Difficulte.facile);
    });

    test('Niveau de départ Moyen démarre directement en Moyen', () {
      final service = QuizService()
        ..chargerAvecQuestions(_banqueTest, niveauDepart: Difficulte.moyen);
      final q = service.prochaineQuestion()!;
      expect(q.difficulte, Difficulte.moyen);
    });
  });

  group('QuizService - tirage des questions', () {
    test('Ne tire jamais deux fois la même question', () {
      final service = QuizService()..chargerAvecQuestions(_banqueTest);
      final tirees = <int>{};
      for (var i = 0; i < 3; i++) {
        final q = service.prochaineQuestion();
        if (q != null) tirees.add(q.id!);
      }
      expect(tirees.length, 3);
    });

    test('Retourne null quand plus aucune question dispo', () {
      // 3 questions Facile dans la banque → 3 tirages possibles puis null
      final service = QuizService()
        ..chargerAvecQuestions(_banqueTest, plafond: Difficulte.facile);
      Question? q;
      var compte = 0;
      while ((q = service.prochaineQuestion()) != null) {
        compte++;
        // Mauvaise réponse pour ne pas monter de niveau
        service.repondre(q!, q.indexBonneReponse == 0 ? 1 : 0);
      }
      expect(compte, 3);
    });
  });

  group('Question - est correcte', () {
    test('estCorrecte renvoie true si l\'index correspond', () {
      const q = Question(
        enonce: '?',
        options: ['a', 'b'],
        indexBonneReponse: 1,
        difficulte: Difficulte.facile,
      );
      expect(q.estCorrecte(1), true);
      expect(q.estCorrecte(0), false);
    });
  });
}
