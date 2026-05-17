import 'package:flutter/material.dart';
import '../models/question.dart';
import '../services/base_donnees.dart';
import '../utils/styles.dart';
import '../widgets/etat_vide.dart';

class PageAdminQuestions extends StatefulWidget {
  const PageAdminQuestions({super.key});

  @override
  State<PageAdminQuestions> createState() => _EtatPageAdminQuestions();
}

class _EtatPageAdminQuestions extends State<PageAdminQuestions> {
  late Future<List<Question>> _futureQuestions;

  @override
  void initState() {
    super.initState();
    _rafraichir();
  }

  void _rafraichir() {
    setState(() {
      _futureQuestions = BaseDonnees.instance.toutesLesQuestions();
    });
  }

  Future<void> _ouvrirFormulaire({Question? existante}) async {
    final resultat = await showDialog<bool>(
      context: context,
      builder: (_) => _FormulaireQuestion(question: existante),
    );
    if (resultat == true) _rafraichir();
  }

  Future<void> _supprimer(Question q) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette question ?'),
        content: Text(q.enonce),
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
    if (confirme == true && q.id != null) {
      await BaseDonnees.instance.supprimerQuestion(q.id!);
      _rafraichir();
    }
  }

  Color _couleurDiff(Difficulte d) {
    switch (d) {
      case Difficulte.facile:
        return const Color(0xFF00B894);
      case Difficulte.moyen:
        return const Color(0xFFFDCB6E);
      case Difficulte.difficile:
        return const Color(0xFFE17055);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppCouleurs.fond,
      appBar: AppBar(
        title: const Text('Questions'),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
        backgroundColor: AppCouleurs.principal,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Question>>(
        future: _futureQuestions,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final qs = snap.data!;
          if (qs.isEmpty) {
            return EtatVide(
              icone: Icons.quiz,
              titre: 'Aucune question',
              sousTitre: 'Ajoute la première question avec le bouton ci-dessous',
              labelAction: 'Ajouter une question',
              onAction: () => _ouvrirFormulaire(),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: qs.length,
            itemBuilder: (ctx, i) {
              final q = qs[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _couleurDiff(q.difficulte),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(q.difficulte.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11)),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.edit,
                              color: AppCouleurs.principal),
                          onPressed: () => _ouvrirFormulaire(existante: q),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppCouleurs.erreur),
                          onPressed: () => _supprimer(q),
                        ),
                      ],
                    ),
                    Text(q.enonce,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    for (var j = 0; j < q.options.length; j++)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Row(
                          children: [
                            Icon(
                              j == q.indexBonneReponse
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              size: 16,
                              color: j == q.indexBonneReponse
                                  ? AppCouleurs.succes
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                                child: Text(q.options[j],
                                    style: const TextStyle(fontSize: 13))),
                          ],
                        ),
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

class _FormulaireQuestion extends StatefulWidget {
  final Question? question;
  const _FormulaireQuestion({this.question});

  @override
  State<_FormulaireQuestion> createState() => _EtatFormulaireQuestion();
}

class _EtatFormulaireQuestion extends State<_FormulaireQuestion> {
  late TextEditingController _enonce;
  late List<TextEditingController> _options;
  int _bonneReponse = 0;
  Difficulte _difficulte = Difficulte.facile;

  @override
  void initState() {
    super.initState();
    final q = widget.question;
    _enonce = TextEditingController(text: q?.enonce ?? '');
    final opts = q?.options ?? ['', '', '', ''];
    _options = List.generate(4,
        (i) => TextEditingController(text: i < opts.length ? opts[i] : ''));
    _bonneReponse = q?.indexBonneReponse ?? 0;
    _difficulte = q?.difficulte ?? Difficulte.facile;
  }

  Future<void> _enregistrer() async {
    if (_enonce.text.trim().isEmpty ||
        _options.any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tous les champs sont requis')),
      );
      return;
    }
    final q = Question(
      id: widget.question?.id,
      enonce: _enonce.text.trim(),
      options: _options.map((c) => c.text.trim()).toList(),
      indexBonneReponse: _bonneReponse,
      difficulte: _difficulte,
    );
    if (widget.question == null) {
      await BaseDonnees.instance.ajouterQuestion(q);
    } else {
      await BaseDonnees.instance.modifierQuestion(q);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.question == null ? 'Nouvelle question' : 'Modifier'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _enonce,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Énoncé',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Difficulte>(
                initialValue: _difficulte,
                decoration: const InputDecoration(
                  labelText: 'Difficulté',
                  border: OutlineInputBorder(),
                ),
                items: Difficulte.values
                    .map((d) =>
                        DropdownMenuItem(value: d, child: Text(d.name)))
                    .toList(),
                onChanged: (v) => setState(() => _difficulte = v!),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Options (cocher la bonne) :',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              for (var i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Radio<int>(
                        value: i,
                        groupValue: _bonneReponse,
                        onChanged: (v) => setState(() => _bonneReponse = v!),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _options[i],
                          decoration: InputDecoration(
                            labelText: 'Option ${i + 1}',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler')),
        ElevatedButton(
          onPressed: _enregistrer,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppCouleurs.principal,
            foregroundColor: Colors.white,
          ),
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
