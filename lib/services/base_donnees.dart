import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/categorie.dart';
import '../models/question.dart';
import '../models/score.dart';
import '../models/utilisateur.dart';
import '../utils/banque_questions.dart';
import 'mot_de_passe.dart';

class BaseDonnees {
  static final BaseDonnees instance = BaseDonnees._interne();
  BaseDonnees._interne();

  Database? _db;

  // Fallback mémoire pour le web
  final List<Utilisateur> _usersMem = [];
  final List<Categorie> _catsMem = [];
  final List<Question> _questionsMem = [];
  final List<Score> _scoresMem = [];
  int _seqUser = 0;
  int _seqCat = 0;
  int _seqQ = 0;
  int _seqS = 0;
  bool _memoireInitialisee = false;

  Future<Database> get base async {
    if (_db != null) return _db!;
    _db = await _ouvrir();
    return _db!;
  }

  Future<Database> _ouvrir() async {
    final dossier = await getDatabasesPath();
    final chemin = join(dossier, 'quiz.db');

    return await openDatabase(
      chemin,
      version: 2,
      onCreate: (db, version) async {
        await _creerTables(db);
        await _seed(db);
      },
      onUpgrade: (db, ancienne, nouvelle) async {
        // Migration destructive : on recrée tout pour intégrer les catégories.
        await db.execute('DROP TABLE IF EXISTS scores');
        await db.execute('DROP TABLE IF EXISTS questions');
        await db.execute('DROP TABLE IF EXISTS categories');
        await db.execute('DROP TABLE IF EXISTS utilisateurs');
        await _creerTables(db);
        await _seed(db);
      },
    );
  }

  Future<void> _creerTables(Database db) async {
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        mot_de_passe TEXT NOT NULL,
        role TEXT NOT NULL,
        date_inscription TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT UNIQUE NOT NULL,
        icone_nom TEXT NOT NULL,
        couleur_hex INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        categorie_id INTEGER,
        enonce TEXT NOT NULL,
        options TEXT NOT NULL,
        index_bonne_reponse INTEGER NOT NULL,
        difficulte TEXT NOT NULL,
        FOREIGN KEY(categorie_id) REFERENCES categories(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE scores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateur_id INTEGER NOT NULL,
        points INTEGER NOT NULL,
        questions_repondues INTEGER NOT NULL,
        niveau_atteint TEXT NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY(utilisateur_id) REFERENCES utilisateurs(id)
      )
    ''');
  }

  Future<void> _seed(Database db) async {
    await db.insert('utilisateurs', {
      'nom': 'Admin',
      'email': emailAdminDemo,
      'mot_de_passe': MotDePasse.hacher(motDePasseAdminDemo),
      'role': 'admin',
      'date_inscription': DateTime.now().toIso8601String(),
    });

    for (final c in categoriesInitiales) {
      final catId = await db.insert('categories', {
        'nom': c['nom'],
        'icone_nom': c['icone'],
        'couleur_hex': c['couleur'],
      });
      final questions = questionsParCategorie[c['nom']] ?? [];
      for (final q in questions) {
        await db.insert('questions', {
          'categorie_id': catId,
          'enonce': q.enonce,
          'options': jsonEncode(q.options),
          'index_bonne_reponse': q.indexBonneReponse,
          'difficulte': q.difficulte.name,
        });
      }
    }
  }

  /// Compte administrateur créé au premier lancement, pour la démo locale.
  static const String emailAdminDemo = 'admin@quiz.com';
  static const String motDePasseAdminDemo = 'admin123';

  void _initMemoireSiBesoin() {
    if (_memoireInitialisee) return;
    _memoireInitialisee = true;

    _usersMem.add(Utilisateur(
      id: ++_seqUser,
      nom: 'Admin',
      email: emailAdminDemo,
      motDePasseHash: MotDePasse.hacher(motDePasseAdminDemo,
          iterations: MotDePasse.iterationsWeb),
      role: RoleUtilisateur.admin,
      dateInscription: DateTime.now(),
    ));

    for (final c in categoriesInitiales) {
      final catId = ++_seqCat;
      _catsMem.add(Categorie(
        id: catId,
        nom: c['nom'] as String,
        iconeNom: c['icone'] as String,
        couleurHex: c['couleur'] as int,
      ));
      final qs = questionsParCategorie[c['nom']] ?? [];
      for (final q in qs) {
        _questionsMem.add(Question(
          id: ++_seqQ,
          categorieId: catId,
          enonce: q.enonce,
          options: q.options,
          indexBonneReponse: q.indexBonneReponse,
          difficulte: q.difficulte,
        ));
      }
    }
  }

  // ========== UTILISATEURS ==========

  Future<Utilisateur?> chercherParEmail(String email) async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      try {
        return _usersMem.firstWhere((u) => u.email == email);
      } catch (_) {
        return null;
      }
    }
    final db = await base;
    final r =
        await db.query('utilisateurs', where: 'email = ?', whereArgs: [email]);
    if (r.isEmpty) return null;
    return Utilisateur.depuisMap(r.first);
  }

  Future<int> inscrire(Utilisateur u) async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      final id = ++_seqUser;
      _usersMem.add(Utilisateur(
        id: id,
        nom: u.nom,
        email: u.email,
        motDePasseHash: u.motDePasseHash,
        role: u.role,
        dateInscription: u.dateInscription,
      ));
      return id;
    }
    final db = await base;
    return await db.insert('utilisateurs', u.versMap());
  }

  Future<List<Utilisateur>> tousLesUtilisateurs() async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      return List.from(_usersMem);
    }
    final db = await base;
    final r = await db.query('utilisateurs', orderBy: 'date_inscription DESC');
    return r.map(Utilisateur.depuisMap).toList();
  }

  Future<void> supprimerUtilisateur(int id) async {
    if (kIsWeb) {
      _usersMem.removeWhere((u) => u.id == id);
      _scoresMem.removeWhere((s) => s.utilisateurId == id);
      return;
    }
    final db = await base;
    await db.delete('scores', where: 'utilisateur_id = ?', whereArgs: [id]);
    await db.delete('utilisateurs', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> mettreAJourMotDePasse(int id, String motDePasseHash) async {
    if (kIsWeb) {
      final i = _usersMem.indexWhere((u) => u.id == id);
      if (i < 0) return;
      final v = _usersMem[i];
      _usersMem[i] = Utilisateur(
        id: v.id,
        nom: v.nom,
        email: v.email,
        motDePasseHash: motDePasseHash,
        role: v.role,
        dateInscription: v.dateInscription,
      );
      return;
    }
    final db = await base;
    await db.update('utilisateurs', {'mot_de_passe': motDePasseHash},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> changerRole(int id, RoleUtilisateur role) async {
    if (kIsWeb) {
      final i = _usersMem.indexWhere((u) => u.id == id);
      if (i < 0) return;
      final v = _usersMem[i];
      _usersMem[i] = Utilisateur(
        id: v.id,
        nom: v.nom,
        email: v.email,
        motDePasseHash: v.motDePasseHash,
        role: role,
        dateInscription: v.dateInscription,
      );
      return;
    }
    final db = await base;
    await db.update('utilisateurs', {'role': role.name},
        where: 'id = ?', whereArgs: [id]);
  }

  // ========== CATÉGORIES ==========

  Future<List<Categorie>> toutesLesCategories() async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      return List.from(_catsMem);
    }
    final db = await base;
    final r = await db.query('categories', orderBy: 'nom');
    return r.map(Categorie.depuisMap).toList();
  }

  // ========== QUESTIONS ==========

  Future<List<Question>> toutesLesQuestions() async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      return List.from(_questionsMem);
    }
    final db = await base;
    final r = await db.query('questions', orderBy: 'difficulte, id');
    return r.map(Question.depuisMap).toList();
  }

  Future<List<Question>> questionsParCategorieEtNiveau(
      int categorieId, Difficulte d) async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      return _questionsMem
          .where((q) => q.categorieId == categorieId && q.difficulte == d)
          .toList();
    }
    final db = await base;
    final r = await db.query('questions',
        where: 'categorie_id = ? AND difficulte = ?',
        whereArgs: [categorieId, d.name]);
    return r.map(Question.depuisMap).toList();
  }

  Future<List<Question>> questionsParCategorieId(int categorieId) async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      return _questionsMem.where((q) => q.categorieId == categorieId).toList();
    }
    final db = await base;
    final r = await db.query('questions',
        where: 'categorie_id = ?', whereArgs: [categorieId]);
    return r.map(Question.depuisMap).toList();
  }

  Future<int> ajouterQuestion(Question q) async {
    if (kIsWeb) {
      _initMemoireSiBesoin();
      final id = ++_seqQ;
      _questionsMem.add(Question(
        id: id,
        categorieId: q.categorieId,
        enonce: q.enonce,
        options: q.options,
        indexBonneReponse: q.indexBonneReponse,
        difficulte: q.difficulte,
      ));
      return id;
    }
    final db = await base;
    return await db.insert('questions', q.versMap());
  }

  Future<void> modifierQuestion(Question q) async {
    if (kIsWeb) {
      final i = _questionsMem.indexWhere((x) => x.id == q.id);
      if (i >= 0) _questionsMem[i] = q;
      return;
    }
    final db = await base;
    await db.update('questions', q.versMap(),
        where: 'id = ?', whereArgs: [q.id]);
  }

  Future<void> supprimerQuestion(int id) async {
    if (kIsWeb) {
      _questionsMem.removeWhere((q) => q.id == id);
      return;
    }
    final db = await base;
    await db.delete('questions', where: 'id = ?', whereArgs: [id]);
  }

  // ========== SCORES ==========

  Future<int> ajouterScore(Score s) async {
    if (kIsWeb) {
      final id = ++_seqS;
      _scoresMem.add(Score(
        id: id,
        utilisateurId: s.utilisateurId,
        points: s.points,
        questionsRepondues: s.questionsRepondues,
        niveauAtteint: s.niveauAtteint,
        date: s.date,
      ));
      return id;
    }
    final db = await base;
    return await db.insert('scores', s.versMap());
  }

  Future<List<Score>> scoresUtilisateur(int utilisateurId) async {
    if (kIsWeb) {
      return _scoresMem
          .where((s) => s.utilisateurId == utilisateurId)
          .toList()
          .reversed
          .toList();
    }
    final db = await base;
    final r = await db.query('scores',
        where: 'utilisateur_id = ?',
        whereArgs: [utilisateurId],
        orderBy: 'date DESC');
    return r.map(Score.depuisMap).toList();
  }

  Future<int> meilleurScoreUtilisateur(int utilisateurId) async {
    if (kIsWeb) {
      final s = _scoresMem.where((s) => s.utilisateurId == utilisateurId);
      if (s.isEmpty) return 0;
      return s.map((x) => x.points).reduce((a, b) => a > b ? a : b);
    }
    final db = await base;
    final r = await db.rawQuery(
        'SELECT MAX(points) AS max FROM scores WHERE utilisateur_id = ?',
        [utilisateurId]);
    final m = r.first['max'];
    return m is int ? m : 0;
  }

  Future<void> effacerScoresUtilisateur(int utilisateurId) async {
    if (kIsWeb) {
      _scoresMem.removeWhere((s) => s.utilisateurId == utilisateurId);
      return;
    }
    final db = await base;
    await db.delete('scores',
        where: 'utilisateur_id = ?', whereArgs: [utilisateurId]);
  }
}
