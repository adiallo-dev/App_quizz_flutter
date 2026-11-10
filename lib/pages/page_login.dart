import 'package:flutter/material.dart';
import '../services/base_donnees.dart';
import '../services/auth_service.dart';
import '../utils/styles.dart';
import '../widgets/carte_survol.dart';
import 'page_accueil.dart';
import 'page_inscription.dart';

class PageLogin extends StatefulWidget {
  const PageLogin({super.key});

  @override
  State<PageLogin> createState() => _EtatPageLogin();
}

class _EtatPageLogin extends State<PageLogin> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _chargement = false;
  bool _voirMotDePasse = false;
  String? _erreur;

  Future<void> _connecter() async {
    setState(() {
      _chargement = true;
      _erreur = null;
    });
    final err =
        await AuthService.instance.connecter(_email.text, _motDePasse.text);
    if (!mounted) return;
    setState(() => _chargement = false);
    if (err != null) {
      setState(() => _erreur = err);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PageAccueil()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final largeur = MediaQuery.of(context).size.width;
    final estLarge = largeur > 720;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppCouleurs.gradientPrincipal),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: estLarge
                    ? _layoutLarge()
                    : _layoutCompact(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layoutLarge() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 30, offset: Offset(0, 12)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: _contenuFormulaire(),
      ),
    );
  }

  Widget _layoutCompact() {
    return Column(
      children: [
        _entete(),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26,
                  blurRadius: 30,
                  offset: Offset(0, 12)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _contenuFormulaire(),
          ),
        ),
      ],
    );
  }

  Widget _entete() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border:
                Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
          ),
          child: const Icon(Icons.psychology_alt,
              size: 56, color: Colors.white),
        ),
        const SizedBox(height: 12),
        const Text(
          'Quiz Progressif',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _contenuFormulaire() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bon retour 👋',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppCouleurs.principal,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Connecte-toi pour reprendre tes quiz',
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
        const SizedBox(height: 24),
        _champ(
          controleur: _email,
          label: 'Email',
          icone: Icons.mail_outline,
          typeClavier: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        _champ(
          controleur: _motDePasse,
          label: 'Mot de passe',
          icone: Icons.lock_outline,
          obscurci: !_voirMotDePasse,
          iconeFin: IconButton(
            icon: Icon(_voirMotDePasse
                ? Icons.visibility_off
                : Icons.visibility),
            onPressed: () =>
                setState(() => _voirMotDePasse = !_voirMotDePasse),
          ),
        ),
        if (_erreur != null) ...[
          const SizedBox(height: 14),
          _zoneErreur(_erreur!),
        ],
        const SizedBox(height: 22),
        _boutonPrincipal(),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Pas encore de compte ? ',
                style: TextStyle(color: Colors.grey)),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PageInscription()),
                ),
                child: const Text(
                  'S\'inscrire',
                  style: TextStyle(
                    color: AppCouleurs.principal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppCouleurs.fond,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              const Text('🔑 Compte admin de démo',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                '${BaseDonnees.emailAdminDemo} / ${BaseDonnees.motDePasseAdminDemo}',
                style: const TextStyle(
                    color: AppCouleurs.principal,
                    fontFamily: 'monospace',
                    fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _champ({
    required TextEditingController controleur,
    required String label,
    required IconData icone,
    TextInputType? typeClavier,
    bool obscurci = false,
    Widget? iconeFin,
  }) {
    return TextField(
      controller: controleur,
      keyboardType: typeClavier,
      obscureText: obscurci,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icone, color: AppCouleurs.principal),
        suffixIcon: iconeFin,
        filled: true,
        fillColor: AppCouleurs.fond,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppCouleurs.principal, width: 2),
        ),
      ),
    );
  }

  Widget _zoneErreur(String texte) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppCouleurs.erreur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppCouleurs.erreur.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline,
              color: AppCouleurs.erreur, size: 20),
          const SizedBox(width: 8),
          Expanded(
              child: Text(texte,
                  style: const TextStyle(color: AppCouleurs.erreur))),
        ],
      ),
    );
  }

  Widget _boutonPrincipal() {
    return CarteSurvol(
      borderRadius: BorderRadius.circular(14),
      onTap: _chargement ? null : _connecter,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppCouleurs.principal, Color(0xFF341F97)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: _chargement
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5),
                )
              : const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.login, color: Colors.white),
                    SizedBox(width: 8),
                    Text(
                      'Se connecter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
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
