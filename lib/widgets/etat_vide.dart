import 'package:flutter/material.dart';
import '../utils/styles.dart';

class EtatVide extends StatelessWidget {
  final IconData icone;
  final String titre;
  final String? sousTitre;
  final String? labelAction;
  final VoidCallback? onAction;

  const EtatVide({
    super.key,
    this.icone = Icons.inbox,
    required this.titre,
    this.sousTitre,
    this.labelAction,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppCouleurs.fond,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, size: 64, color: AppCouleurs.principal),
            ),
            const SizedBox(height: 20),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3436),
              ),
            ),
            if (sousTitre != null) ...[
              const SizedBox(height: 8),
              Text(
                sousTitre!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
            if (labelAction != null && onAction != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(labelAction!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppCouleurs.principal,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
