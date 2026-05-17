import 'package:flutter/material.dart';
import '../models/question.dart';
import '../utils/styles.dart';

class BarreScore extends StatelessWidget {
  final int score;
  final Difficulte difficulte;
  final int numeroQuestion;

  const BarreScore({
    super.key,
    required this.score,
    required this.difficulte,
    required this.numeroQuestion,
  });

  String _labelDifficulte() {
    switch (difficulte) {
      case Difficulte.facile:
        return 'Facile';
      case Difficulte.moyen:
        return 'Moyen';
      case Difficulte.difficile:
        return 'Difficile';
    }
  }

  Color _couleurDifficulte() {
    switch (difficulte) {
      case Difficulte.facile:
        return const Color(0xFF00B894);
      case Difficulte.moyen:
        return const Color(0xFFFDCB6E);
      case Difficulte.difficile:
        return const Color(0xFFE17055);
    }
  }

  IconData _iconeDifficulte() {
    switch (difficulte) {
      case Difficulte.facile:
        return Icons.sentiment_satisfied;
      case Difficulte.moyen:
        return Icons.sentiment_neutral;
      case Difficulte.difficile:
        return Icons.local_fire_department;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppCouleurs.principal.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Question',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              Text('#$numeroQuestion',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppCouleurs.principal)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: _couleurDifficulte(),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Icon(_iconeDifficulte(), color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(_labelDifficulte(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    )),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Score',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
              Row(
                children: [
                  const Icon(Icons.stars, color: Color(0xFFFDCB6E), size: 20),
                  const SizedBox(width: 4),
                  Text('$score',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppCouleurs.principal)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
