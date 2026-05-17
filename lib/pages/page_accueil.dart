import 'package:flutter/material.dart';
import '../models/categorie.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/carte_survol.dart';
import '../widgets/etat_vide.dart';
import 'page_admin.dart';
import 'page_historique.dart';
import 'page_login.dart';
import 'page_selection_niveau.dart';
import 'page_statistiques.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({super.key});

  @override
  State<PageAccueil> createState() => _EtatPageAccueil();
}

class _EtatPageAccueil extends State<PageAccueil> {
  int _meilleurScore = 0;
  late Future<List<Categorie>> _futureCategories;

  @override
  void initState() {
    super.initState();
    _futureCategories = BaseDonnees.instance.toutesLesCategories();
    _chargerScore();
  }

  Future<void> _chargerScore() async {
    final u = AuthService.instance.utilisateurCourant;
    if (u == null) return;
    final s = await BaseDonnees.instance.meilleurScoreUtilisateur(u.id!);
    if (mounted) setState(() => _meilleurScore = s);
  }

  void _deconnecter() {
    AuthService.instance.deconnecter();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PageLogin()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = AuthService.instance.utilisateurCourant;
    if (u == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      body: SafeArea(
        child: Column(
          children: [
            // En-tête
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              decoration: const BoxDecoration(
                gradient: AppCouleurs.gradientPrincipal,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white,
                        child: Text(
                          u.nom.isNotEmpty ? u.nom[0].toUpperCase() : '?',
                          style: const TextStyle(
                              color: AppCouleurs.principal,
                              fontWeight: FontWeight.bold,
                              fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Salut ${u.nom} 👋',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                )),
                            Text(
                              u.estAdmin ? 'Administrateur' : 'Joueur',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      _boutonIconeTransparent(
                        icone: Icons.history,
                        tooltip: 'Historique',
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PageHistorique()));
                          _chargerScore();
                        },
                      ),
                      const SizedBox(width: 4),
                      _boutonIconeTransparent(
                        icone: Icons.bar_chart,
                        tooltip: 'Statistiques',
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const PageStatistiques())),
                      ),
                      const SizedBox(width: 4),
                      _boutonIconeTransparent(
                        icone: Icons.logout,
                        tooltip: 'Déconnexion',
                        onTap: _deconnecter,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.emoji_events,
                              color: Color(0xFFFDCB6E), size: 28),
                        ),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Meilleur score',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            Text(
                              '$_meilleurScore pts',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (u.estAdmin)
                          CarteSurvol(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const PageAdmin())),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.admin_panel_settings,
                                      size: 18, color: Colors.black87),
                                  SizedBox(width: 4),
                                  Text('Admin',
                                      style: TextStyle(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Grille catégories
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Row(
                children: const [
                  Icon(Icons.category, color: AppCouleurs.principal),
                  SizedBox(width: 8),
                  Text(
                    'Choisis une catégorie',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppCouleurs.principal,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Categorie>>(
                future: _futureCategories,
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cats = snap.data!;
                  if (cats.isEmpty) {
                    return const EtatVide(
                      icone: Icons.category_outlined,
                      titre: 'Aucune catégorie',
                      sousTitre: 'Demande à un admin d\'en créer',
                    );
                  }
                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 160,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: cats.length,
                    itemBuilder: (ctx, i) => _carteCategorie(cats[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _boutonIconeTransparent(
      {required IconData icone,
      required String tooltip,
      required VoidCallback onTap}) {
    return CarteSurvol(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icone, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _carteCategorie(Categorie c) {
    return CarteSurvol(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PageSelectionNiveau(categorie: c)),
        );
        _chargerScore();
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c.couleur, c.couleur.withValues(alpha: 0.75)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
                child: Icon(c.icone, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                c.nom,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
