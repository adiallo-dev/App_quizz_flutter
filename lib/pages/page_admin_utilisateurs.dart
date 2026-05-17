import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/utilisateur.dart';
import '../services/auth_service.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/etat_vide.dart';

class PageAdminUtilisateurs extends StatefulWidget {
  const PageAdminUtilisateurs({super.key});

  @override
  State<PageAdminUtilisateurs> createState() => _EtatPageAdminUtilisateurs();
}

class _EtatPageAdminUtilisateurs extends State<PageAdminUtilisateurs> {
  late Future<List<Utilisateur>> _future;

  @override
  void initState() {
    super.initState();
    _rafraichir();
  }

  void _rafraichir() {
    setState(() {
      _future = BaseDonnees.instance.tousLesUtilisateurs();
    });
  }

  Future<void> _supprimer(Utilisateur u) async {
    if (u.id == AuthService.instance.utilisateurCourant?.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de supprimer son propre compte')),
      );
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer ${u.nom} ?'),
        content: const Text('Cette action supprime aussi ses scores.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: TextButton.styleFrom(foregroundColor: AppCouleurs.erreur),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok == true && u.id != null) {
      await BaseDonnees.instance.supprimerUtilisateur(u.id!);
      _rafraichir();
    }
  }

  Future<void> _changerRole(Utilisateur u) async {
    if (u.id == null) return;
    final nouveau = u.role == RoleUtilisateur.admin
        ? RoleUtilisateur.joueur
        : RoleUtilisateur.admin;
    await BaseDonnees.instance.changerRole(u.id!, nouveau);
    _rafraichir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      appBar: AppBar(
        title: const Text('Utilisateurs'),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Utilisateur>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snap.data!;
          if (users.isEmpty) {
            return const EtatVide(
              icone: Icons.people_outline,
              titre: 'Aucun utilisateur',
              sousTitre: 'Les comptes inscrits apparaîtront ici',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            itemBuilder: (ctx, i) {
              final u = users[i];
              final estCourant =
                  u.id == AuthService.instance.utilisateurCourant?.id;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: u.estAdmin
                          ? Colors.amber
                          : AppCouleurs.principal,
                      child: Text(
                        u.nom.isNotEmpty ? u.nom[0].toUpperCase() : '?',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(u.nom,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                              ),
                              if (estCourant)
                                const Padding(
                                  padding: EdgeInsets.only(left: 6),
                                  child: Text('(vous)',
                                      style: TextStyle(
                                          fontSize: 11, color: Colors.grey)),
                                ),
                            ],
                          ),
                          Text(u.email,
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.grey)),
                          Text(
                            'Inscrit le ${DateFormat('dd/MM/yyyy').format(u.dateInscription)}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: u.estAdmin
                                ? Colors.amber
                                : AppCouleurs.secondaire,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            u.role.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                u.estAdmin
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                size: 20,
                                color: AppCouleurs.principal,
                              ),
                              tooltip: u.estAdmin
                                  ? 'Rétrograder en joueur'
                                  : 'Promouvoir admin',
                              onPressed: () => _changerRole(u),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  size: 20, color: AppCouleurs.erreur),
                              onPressed: () => _supprimer(u),
                            ),
                          ],
                        ),
                      ],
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
