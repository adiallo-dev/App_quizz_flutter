import 'package:flutter/material.dart';
import '../utils/styles.dart';

class CarteQuestion extends StatelessWidget {
  final String enonce;

  const CarteQuestion({super.key, required this.enonce});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppCouleurs.principal.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: AppCouleurs.secondaire.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppCouleurs.fond,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.help_outline,
                color: AppCouleurs.principal, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            enonce,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D3436),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
