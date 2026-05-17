import 'dart:async';
import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/quiz_service.dart';
import '../utils/styles.dart';
import '../widgets/barre_score.dart';
import '../widgets/carte_question.dart';
import '../widgets/bouton_reponse.dart';
import '../widgets/timer_question.dart';
import 'page_resultat.dart';

class PageQuiz extends StatefulWidget {
  final int? categorieId;
  final Difficulte niveauDepart;
  final Difficulte plafondDifficulte;
  const PageQuiz({
    super.key,
    this.categorieId,
    this.niveauDepart = Difficulte.facile,
    this.plafondDifficulte = Difficulte.difficile,
  });

  @override
  State<PageQuiz> createState() => _EtatPageQuiz();
}

class _EtatPageQuiz extends State<PageQuiz> {
  static const int _dureeQuestion = 15;

  final QuizService _service = QuizService();
  Question? _questionCourante;
  int? _indexChoisi;
  bool _afficheReponse = false;
  bool? _derniereCorrecte;
  bool _prete = false;

  Timer? _timer;
  int _secondesRestantes = _dureeQuestion;

  @override
  void initState() {
    super.initState();
    _initialiser();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initialiser() async {
    await _service.charger(
      categorieId: widget.categorieId,
      niveauDepart: widget.niveauDepart,
      plafond: widget.plafondDifficulte,
    );
    _afficherQuestion(_service.prochaineQuestion());
    if (mounted) setState(() => _prete = true);
  }

  void _afficherQuestion(Question? q) {
    if (!mounted) return;
    setState(() {
      _questionCourante = q;
      _indexChoisi = null;
      _afficheReponse = false;
      _derniereCorrecte = null;
      _secondesRestantes = _dureeQuestion;
    });
    if (q != null) _demarrerTimer();
  }

  void _demarrerTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondesRestantes--);
      if (_secondesRestantes <= 0) {
        _timer?.cancel();
        _tempsEcoule();
      }
    });
  }

  void _tempsEcoule() {
    // Réponse "fausse" automatique
    final q = _questionCourante;
    if (q == null || _afficheReponse) return;
    _service.repondre(q, -1); // index -1 → toujours faux
    setState(() {
      _afficheReponse = true;
      _derniereCorrecte = false;
      _indexChoisi = null;
    });
  }

  void _surReponseChoisie(int index) {
    if (_afficheReponse) return;
    _timer?.cancel();
    final correcte = _service.repondre(_questionCourante!, index);
    setState(() {
      _indexChoisi = index;
      _afficheReponse = true;
      _derniereCorrecte = correcte;
    });
  }

  void _passerSuivant() {
    final prochaine = _service.prochaineQuestion();
    if (prochaine == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PageResultat(
            scoreFinal: _service.score,
            questionsRepondues: _service.nombreQuestionsPosees,
            niveauAtteint: _service.difficulteActuelle,
          ),
        ),
      );
      return;
    }
    _afficherQuestion(prochaine);
  }

  Widget _bannierFeedback() {
    if (_derniereCorrecte == null) return const SizedBox.shrink();
    final ok = _derniereCorrecte!;
    final tempsExpire = _indexChoisi == null && !ok;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ok ? AppCouleurs.succes : AppCouleurs.erreur,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            tempsExpire
                ? Icons.timer_off
                : (ok ? Icons.check_circle : Icons.cancel),
            color: Colors.white,
            size: 24,
          ),
          const SizedBox(width: 10),
          Text(
            tempsExpire ? 'Temps écoulé !' : (ok ? 'Trouvé !' : 'Non trouvé'),
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _ecranVide(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Retour'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppCouleurs.principal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_prete) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final q = _questionCourante;
    if (q == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: _ecranVide(
            'Aucune question disponible pour ce niveau.\nDemande à un admin d\'en ajouter.'),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Quiz en cours',
            style: TextStyle(
                color: AppCouleurs.principal, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: AppCouleurs.principal),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: TimerQuestion(
              secondesRestantes: _secondesRestantes,
              secondesTotal: _dureeQuestion,
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppCouleurs.gradientDoux),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                BarreScore(
                  score: _service.score,
                  difficulte: _service.difficulteActuelle,
                  numeroQuestion: _service.nombreQuestionsPosees,
                ),
                CarteQuestion(enonce: q.enonce),
                Expanded(
                  child: ListView.builder(
                    itemCount: q.options.length,
                    itemBuilder: (context, i) {
                      bool? etat;
                      if (_afficheReponse) {
                        if (i == q.indexBonneReponse) {
                          etat = true;
                        } else if (i == _indexChoisi) {
                          etat = false;
                        }
                      }
                      return BoutonReponse(
                        texte: q.options[i],
                        auClic: _afficheReponse
                            ? null
                            : () => _surReponseChoisie(i),
                        estCorrecte: etat,
                        estSelectionne: i == _indexChoisi,
                      );
                    },
                  ),
                ),
                _bannierFeedback(),
                if (_afficheReponse)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _passerSuivant,
                        icon: const Icon(Icons.arrow_forward),
                        label: const Text('Question suivante',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppCouleurs.principal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 6,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
