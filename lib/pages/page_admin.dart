import 'package:flutter/material.dart';
import '../utils/styles.dart';
import 'page_admin_questions.dart';
import 'page_admin_utilisateurs.dart';

class PageAdmin extends StatelessWidget {
  const PageAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      appBar: AppBar(
        title: const Text('Espace administrateur',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _tuile(
              context,
              icone: Icons.quiz,
              titre: 'Gérer les questions',
              description: 'Ajouter, modifier ou supprimer des questions',
              destination: const PageAdminQuestions(),
            ),
            const SizedBox(height: 16),
            _tuile(
              context,
              icone: Icons.people,
              titre: 'Gérer les utilisateurs',
              description: 'Voir, supprimer ou promouvoir des comptes',
              destination: const PageAdminUtilisateurs(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tuile(BuildContext context,
      {required IconData icone,
      required String titre,
      required String description,
      required Widget destination}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => destination),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppCouleurs.fond,
                  shape: BoxShape.circle,
                ),
                child: Icon(icone, color: AppCouleurs.principal, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titre,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(description,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.grey)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
