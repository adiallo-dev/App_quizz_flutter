import 'package:flutter/material.dart';
import '../models/categorie.dart';
import '../models/question.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/carte_survol.dart';
import 'page_quiz.dart';

class PageSelectionNiveau extends StatefulWidget {
  final Categorie categorie;
  const PageSelectionNiveau({super.key, required this.categorie});

  @override
  State<PageSelectionNiveau> createState() => _EtatPageSelectionNiveau();
}

class _EtatPageSelectionNiveau extends State<PageSelectionNiveau> {
  int _meilleurScore = 0;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final u = AuthService.instance.utilisateurCourant;
    if (u == null) return;
    final s = await BaseDonnees.instance.meilleurScoreUtilisateur(u.id!);
    if (mounted) setState(() => _meilleurScore = s);
  }

  Difficulte _plafondDebloque() {
    if (_meilleurScore >= 90) return Difficulte.difficile;
    if (_meilleurScore >= 30) return Difficulte.moyen;
    return Difficulte.facile;
  }

  bool _estDebloque(Difficulte d) => d.index <= _plafondDebloque().index;

  Future<void> _lancerQuiz(Difficulte niveau) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PageQuiz(
          categorieId: widget.categorie.id,
          niveauDepart: niveau,
          plafondDifficulte: _plafondDebloque(),
        ),
      ),
    );
    _charger();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.categorie;
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: c.couleur,
            foregroundColor: Colors.white,
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(c.nom,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c.couleur, c.couleur.withValues(alpha: 0.7)],
                  ),
                ),
                child: Center(
                  child: Icon(c.icone, size: 80, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events,
                        color: Color(0xFFFDCB6E)),
                    const SizedBox(width: 6),
                    Text('Meilleur score : $_meilleurScore pts',
                        style: const TextStyle(
                            color: Colors.grey, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Choisis ton niveau',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppCouleurs.principal)),
                const SizedBox(height: 16),
                _carteNiveau(
                    Difficulte.facile,
                    'Facile',
                    '10 pts/réponse',
                    const Color(0xFF00B894),
                    Icons.sentiment_satisfied),
                _carteNiveau(
                    Difficulte.moyen,
                    'Moyen',
                    '20 pts/réponse — débloqué à 30 pts',
                    const Color(0xFFFDCB6E),
                    Icons.sentiment_neutral),
                _carteNiveau(
                    Difficulte.difficile,
                    'Difficile',
                    '30 pts/réponse — débloqué à 90 pts',
                    const Color(0xFFE17055),
                    Icons.local_fire_department),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _carteNiveau(Difficulte niveau, String titre, String sousTitre,
      Color couleur, IconData icone) {
    final debloque = _estDebloque(niveau);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CarteSurvol(
        active: debloque,
        onTap: debloque ? () => _lancerQuiz(niveau) : null,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: debloque ? Colors.white : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: debloque ? couleur : Colors.grey,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  debloque ? icone : Icons.lock,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titre,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: debloque ? AppCouleurs.principal : Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      sousTitre,
                      style: TextStyle(
                        fontSize: 12,
                        color: debloque ? Colors.grey : Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                debloque ? Icons.play_circle_fill : Icons.lock_outline,
                color: debloque ? couleur : Colors.grey,
                size: 32,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
