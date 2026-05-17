import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/score.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/etat_vide.dart';

class PageHistorique extends StatefulWidget {
  const PageHistorique({super.key});

  @override
  State<PageHistorique> createState() => _EtatPageHistorique();
}

class _EtatPageHistorique extends State<PageHistorique> {
  late Future<List<Score>> _futureScores;

  @override
  void initState() {
    super.initState();
    _rafraichir();
  }

  void _rafraichir() {
    final u = AuthService.instance.utilisateurCourant;
    setState(() {
      _futureScores = u == null
          ? Future.value([])
          : BaseDonnees.instance.scoresUtilisateur(u.id!);
    });
  }

  Future<void> _confirmerEffacement() async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Effacer l\'historique ?'),
        content: const Text('Toutes les parties seront supprimées.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppCouleurs.erreur),
              child: const Text('Effacer')),
        ],
      ),
    );
    if (confirme == true) {
      final u = AuthService.instance.utilisateurCourant;
      if (u != null) {
        await BaseDonnees.instance.effacerScoresUtilisateur(u.id!);
      }
      _rafraichir();
    }
  }

  Color _couleurNiveau(String niveau) {
    switch (niveau) {
      case 'facile':
        return const Color(0xFF00B894);
      case 'moyen':
        return const Color(0xFFFDCB6E);
      case 'difficile':
        return const Color(0xFFE17055);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      appBar: AppBar(
        title: const Text('Historique',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _confirmerEffacement,
            tooltip: 'Effacer l\'historique',
          ),
        ],
      ),
      body: FutureBuilder<List<Score>>(
        future: _futureScores,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final scores = snap.data!;
          if (scores.isEmpty) {
            return const EtatVide(
              icone: Icons.history,
              titre: 'Aucune partie jouée',
              sousTitre: 'Lance ton premier quiz pour voir ton historique ici',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scores.length,
            itemBuilder: (ctx, i) {
              final s = scores[i];
              final dateFormatee =
                  DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(s.date);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppCouleurs.principal.withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppCouleurs.fond,
                        shape: BoxShape.circle,
                      ),
                      child: Text('${s.points}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppCouleurs.principal,
                          )),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${s.questionsRepondues} questions',
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(dateFormatee,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _couleurNiveau(s.niveauAtteint),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        s.niveauAtteint,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
