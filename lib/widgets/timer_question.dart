import 'package:flutter/material.dart';
import '../utils/styles.dart';

class TimerQuestion extends StatelessWidget {
  final int secondesRestantes;
  final int secondesTotal;

  const TimerQuestion({
    super.key,
    required this.secondesRestantes,
    this.secondesTotal = 15,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = secondesRestantes / secondesTotal;
    final couleur = ratio > 0.5
        ? AppCouleurs.succes
        : (ratio > 0.25 ? const Color(0xFFFDCB6E) : AppCouleurs.erreur);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: couleur, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: couleur, size: 18),
          const SizedBox(width: 6),
          Text(
            '${secondesRestantes}s',
            style: TextStyle(
              color: couleur,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            height: 6,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(couleur),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
