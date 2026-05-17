import 'package:flutter/material.dart';
import '../models/question.dart';
import '../models/score.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import 'page_accueil.dart';

class PageResultat extends StatefulWidget {
  final int scoreFinal;
  final int questionsRepondues;
  final Difficulte niveauAtteint;

  const PageResultat({
    super.key,
    required this.scoreFinal,
    required this.questionsRepondues,
    this.niveauAtteint = Difficulte.facile,
  });

  @override
  State<PageResultat> createState() => _EtatPageResultat();
}

class _EtatPageResultat extends State<PageResultat> {
  bool _sauvegarde = false;
  Difficulte? _niveauDebloque; // niveau nouvellement débloqué, si applicable

  @override
  void initState() {
    super.initState();
    _sauvegarderScore();
  }

  Difficulte _plafondPour(int score) {
    if (score >= 90) return Difficulte.difficile;
    if (score >= 30) return Difficulte.moyen;
    return Difficulte.facile;
  }

  Future<void> _sauvegarderScore() async {
    final u = AuthService.instance.utilisateurCourant;
    if (u == null) return;

    final ancienMax =
        await BaseDonnees.instance.meilleurScoreUtilisateur(u.id!);
    final ancienPlafond = _plafondPour(ancienMax);

    final score = Score(
      utilisateurId: u.id!,
      points: widget.scoreFinal,
      questionsRepondues: widget.questionsRepondues,
      niveauAtteint: widget.niveauAtteint.name,
      date: DateTime.now(),
    );
    await BaseDonnees.instance.ajouterScore(score);

    final nouveauMax = widget.scoreFinal > ancienMax
        ? widget.scoreFinal
        : ancienMax;
    final nouveauPlafond = _plafondPour(nouveauMax);

    if (!mounted) return;
    setState(() {
      _sauvegarde = true;
      if (nouveauPlafond.index > ancienPlafond.index) {
        _niveauDebloque = nouveauPlafond;
      }
    });
  }

  String _titre() {
    if (widget.scoreFinal >= 200) return 'Excellent !';
    if (widget.scoreFinal >= 100) return 'Bien joué !';
    if (widget.scoreFinal >= 50) return 'Pas mal';
    return 'Réessaye !';
  }

  String _message() {
    if (widget.scoreFinal >= 200) return 'Tu maîtrises vraiment le sujet 🏆';
    if (widget.scoreFinal >= 100) return 'Belle performance, continue ainsi 👍';
    if (widget.scoreFinal >= 50) return 'Tu peux faire mieux 💪';
    return 'Ne lâche rien, recommence 🔁';
  }

  IconData _icone() {
    if (widget.scoreFinal >= 200) return Icons.emoji_events;
    if (widget.scoreFinal >= 100) return Icons.star;
    if (widget.scoreFinal >= 50) return Icons.thumb_up;
    return Icons.refresh;
  }

  Widget _banniereDeblocage() {
    if (_niveauDebloque == null) return const SizedBox.shrink();
    final nom = _niveauDebloque!.name;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFDCB6E), Color(0xFFE17055)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_open, color: Colors.white, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nouveau niveau débloqué !',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                Text('Tu peux maintenant jouer en ${nom.toUpperCase()}',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppCouleurs.gradientPrincipal),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3), width: 2),
                    ),
                    child: Icon(_icone(), size: 80, color: Colors.amber),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _titre(),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _banniereDeblocage(),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        const Text('Score final',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            )),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.scoreFinal}',
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: AppCouleurs.principal,
                            height: 1,
                          ),
                        ),
                        const Text('points',
                            style: TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 8),
                        Text(
                          '${widget.questionsRepondues} questions répondues',
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF2D3436),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (_sauvegarde)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Icon(Icons.cloud_done,
                                    color: AppCouleurs.succes, size: 16),
                                SizedBox(width: 4),
                                Text('Sauvegardé',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppCouleurs.succes,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _message(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 36),
                  ElevatedButton.icon(
                    onPressed: _sauvegarde
                        ? () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PageAccueil()),
                              (route) => false,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.replay, size: 24),
                    label: Text(
                      _sauvegarde ? 'Rejouer' : 'Sauvegarde...',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppCouleurs.principal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 48, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                      elevation: 8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
