# Quiz Progressif

Application Flutter de quiz avec niveaux progressifs, authentification (joueur / administrateur) et persistance SQLite.

## Sujet

> Application de quiz avec niveaux progressifs. Questions dynamiques, score en temps réel, difficulté croissante.
> **Objectif pédagogique** : manipuler l'état dynamique et la logique conditionnelle.

## Technologies utilisées

| Tech | Rôle |
| --- | --- |
| **Flutter 3.41** | Framework UI cross-platform |
| **Dart 3.11** | Langage |
| **SQLite** (via `sqflite_common_ffi`) | Persistance locale |
| **Android Studio / IntelliJ** | IDE |
| `crypto` | Hash SHA-256 des mots de passe |
| `intl` | Formatage des dates en français |
| `fl_chart` | Graphique de progression |

## Lancer le projet

```bash
flutter pub get
flutter run -d linux        # ou -d chrome
flutter test                # exécute les tests unitaires
```

**Compte administrateur par défaut** (créé automatiquement au premier lancement) :
- Email : `admin@quiz.com`
- Mot de passe : `admin123`

## Structure du projet

```
lib/
├── main.dart                       # Point d'entrée, init SQLite + locale
├── models/
│   ├── question.dart               # Modèle Question + enum Difficulte
│   ├── score.dart                  # Modèle Score (lié à un utilisateur)
│   └── utilisateur.dart            # Modèle Utilisateur + enum RoleUtilisateur
├── services/
│   ├── auth_service.dart           # Inscription, connexion, session
│   ├── base_donnees.dart           # SQLite : CRUD users / questions / scores
│   └── quiz_service.dart           # Logique du quiz (score, montée de niveau)
├── pages/
│   ├── page_login.dart             # Connexion
│   ├── page_inscription.dart       # Inscription
│   ├── page_accueil.dart           # Sélection du niveau
│   ├── page_quiz.dart              # Quiz en cours (StatefulWidget + Timer)
│   ├── page_resultat.dart          # Score final + déblocage de niveau
│   ├── page_historique.dart        # Historique des parties
│   ├── page_statistiques.dart      # Graphique de progression
│   ├── page_admin.dart             # Dashboard admin
│   ├── page_admin_questions.dart   # CRUD des questions
│   └── page_admin_utilisateurs.dart# CRUD des utilisateurs
├── widgets/
│   ├── barre_score.dart            # En-tête (score + niveau + numéro)
│   ├── carte_question.dart         # Affichage de l'énoncé
│   ├── bouton_reponse.dart         # Bouton réponse animé
│   ├── timer_question.dart         # Compte à rebours 15s
│   └── etat_vide.dart              # Empty state réutilisable
└── utils/
    ├── styles.dart                 # Palette de couleurs, gradients
    └── banque_questions.dart       # Questions initiales (seed)

test/
└── quiz_service_test.dart          # 10 tests unitaires
```

## Modèle de données (MCD)

Trois tables, une seule relation 1-N entre `utilisateurs` et `scores`.

```
┌──────────────────────────┐         ┌──────────────────────────┐
│      utilisateurs        │         │         scores           │
├──────────────────────────┤         ├──────────────────────────┤
│ PK id (INT)              │◄────────┤ FK utilisateur_id (INT)  │
│    nom (TEXT)            │  1 → N  │ PK id (INT)              │
│    email (TEXT, UNIQUE)  │         │    points (INT)          │
│    mot_de_passe (TEXT)   │         │    questions_repondues   │
│    role (TEXT)           │         │    niveau_atteint (TEXT) │
│    date_inscription      │         │    date (TEXT)           │
└──────────────────────────┘         └──────────────────────────┘

┌──────────────────────────┐
│        questions         │       (table indépendante : on
├──────────────────────────┤        ne stocke que le score
│ PK id (INT)              │        agrégé d'une partie, pas
│    enonce (TEXT)         │        le détail des réponses)
│    options (TEXT JSON)   │
│    index_bonne_reponse   │
│    difficulte (TEXT)     │
└──────────────────────────┘
```

## Logique métier

### Score
| Difficulté | Points par bonne réponse |
| --- | --- |
| Facile | 10 |
| Moyen | 20 |
| Difficile | 30 |

### Déblocage progressif des niveaux
- **Facile** : toujours débloqué
- **Moyen** : débloqué dès que `meilleur_score >= 30`
- **Difficile** : débloqué dès que `meilleur_score >= 90`

### Montée de difficulté en cours de partie
Après **2 bonnes réponses consécutives**, le joueur monte au niveau suivant (dans la limite du plafond débloqué). Une mauvaise réponse réinitialise le compteur de consécutives.

### Timer
Chaque question doit être répondue en **15 secondes**. À la fin du temps, la question est marquée fausse automatiquement.

## Rôles utilisateurs

| Action | Joueur | Admin |
| --- | --- | --- |
| Jouer un quiz | ✅ | ✅ |
| Voir ses scores et stats | ✅ | ✅ |
| Débloquer les niveaux | ✅ | ✅ |
| Gérer les questions (CRUD) | ❌ | ✅ |
| Gérer les utilisateurs | ❌ | ✅ |
| Promouvoir / rétrograder | ❌ | ✅ |

## Tests unitaires

10 tests couvrent la logique métier de `QuizService` :

```bash
flutter test
```

Exemples :
- Une bonne réponse en Facile rapporte 10 points
- Une mauvaise réponse réinitialise les bonnes réponses consécutives
- 2 bonnes réponses consécutives en Facile → passage en Moyen
- Plafond Facile : ne monte jamais même avec 2 bonnes
- Ne tire jamais deux fois la même question

## Choix techniques justifiés

- **`StatefulWidget` + `setState`** au lieu de Provider/Bloc/Riverpod : conforme à l'objectif pédagogique du sujet (« manipuler l'état dynamique »).
- **`sqflite_common_ffi`** au lieu de `sqflite` classique : permet d'utiliser SQLite **sur Linux desktop** (sqflite ne fonctionne que sur Android/iOS). Même API, mêmes requêtes SQL.
- **Hash SHA-256** des mots de passe via le package `crypto` : pas de mot de passe en clair en base.
- **Singleton** pour `BaseDonnees` et `AuthService` : une seule instance partagée, état cohérent dans toute l'app.
- **Fallback mémoire pour le web** : `kIsWeb` détecte le navigateur et bascule sur une liste in-memory (SQLite natif n'existe pas sur web).

## Auteur

Projet réalisé dans le cadre du cours de Flutter — Licence 3.
