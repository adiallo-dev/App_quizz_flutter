import 'package:flutter/material.dart';

class AppCouleurs {
  static const Color principal = Color(0xFF6C5CE7);
  static const Color secondaire = Color(0xFFA29BFE);
  static const Color fond = Color(0xFFF5F3FF);
  static const Color succes = Color(0xFF00B894);
  static const Color erreur = Color(0xFFE17055);

  static const LinearGradient gradientPrincipal = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C5CE7), Color(0xFF341F97)],
  );

  static const LinearGradient gradientDoux = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF5F3FF), Color(0xFFE9E4FF)],
  );
}
