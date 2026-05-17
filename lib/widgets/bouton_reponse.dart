import 'package:flutter/material.dart';
import '../utils/styles.dart';

class BoutonReponse extends StatelessWidget {
  final String texte;
  final VoidCallback? auClic;
  final bool? estCorrecte; // null = pas encore répondu
  final bool estSelectionne;

  const BoutonReponse({
    super.key,
    required this.texte,
    required this.auClic,
    this.estCorrecte,
    this.estSelectionne = false,
  });

  Color _couleurFond() {
    if (estCorrecte == null) return Colors.white;
    if (estCorrecte == true) return AppCouleurs.succes;
    if (estSelectionne) return AppCouleurs.erreur;
    return Colors.white;
  }

  Color _couleurTexte() {
    if (estCorrecte == null) return const Color(0xFF2D3436);
    if (estCorrecte == true || estSelectionne) return Colors.white;
    return const Color(0xFF2D3436);
  }

  IconData? _icone() {
    if (estCorrecte == true) return Icons.check_circle;
    if (estCorrecte == false && estSelectionne) return Icons.cancel;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final couleur = _couleurFond();
    final couleurTexte = _couleurTexte();
    final icone = _icone();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppCouleurs.principal.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: couleur,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: auClic,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: estCorrecte == null
                      ? AppCouleurs.secondaire.withValues(alpha: 0.4)
                      : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      texte,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: couleurTexte,
                      ),
                    ),
                  ),
                  if (icone != null)
                    Icon(icone, color: couleurTexte, size: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
