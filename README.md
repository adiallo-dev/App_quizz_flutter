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
| `crypto` | HMAC-SHA256, base du hachage PBKDF2 des mots de passe |
| `intl` | Formatage des dates en français |
| `fl_chart` | Graphique de progression |

## Lancer le projet

```bash
flutter pub get
flutter run -d linux        # ou -d chrome
flutter test                # exécute les tests unitaires
```

**Compte administrateur de démonstration** (créé automatiquement au premier lancement) :
- Email : `admin@quiz.com`
- Mot de passe : `admin123`

Ce compte sert uniquement à essayer l'application en local. Il est affiché sur l'écran de connexion, et ne doit jamais être conservé dans une installation réelle.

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
│   ├── mot_de_passe.dart           # Hachage PBKDF2 des mots de passe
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
├── quiz_service_test.dart          # Logique du quiz (10 tests)
├── mot_de_passe_test.dart          # Hachage des mots de passe (9 tests)
└── auth_service_test.dart          # Inscription et connexion sur une vraie base (5 tests)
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

## Tests

24 tests, lancés avec :

```bash
flutter test
```

**Logique du quiz** (10 tests), par exemple :
- Une bonne réponse en Facile rapporte 10 points
- Une mauvaise réponse réinitialise les bonnes réponses consécutives
- 2 bonnes réponses consécutives en Facile → passage en Moyen
- Plafond Facile : ne monte jamais même avec 2 bonnes
- Ne tire jamais deux fois la même question

**Mots de passe** (9 tests) :
- PBKDF2 donne exactement les valeurs des vecteurs de test officiels de la RFC 7914
- Deux utilisateurs avec le même mot de passe ont des hachés différents
- Un haché abîmé est refusé sans faire planter l'application

**Inscription et connexion** (5 tests, sur une vraie base SQLite placée dans un dossier temporaire) :
- Le même message s'affiche pour un email inconnu et pour un mauvais mot de passe
- Un compte créé avec l'ancien hachage se connecte, puis passe automatiquement en PBKDF2

## Choix techniques justifiés

- **`StatefulWidget` + `setState`** au lieu de Provider/Bloc/Riverpod : conforme à l'objectif pédagogique du sujet (« manipuler l'état dynamique »).
- **`sqflite_common_ffi`** au lieu de `sqflite` classique : permet d'utiliser SQLite **sur Linux desktop** (sqflite ne fonctionne que sur Android/iOS). Même API, mêmes requêtes SQL.
- **PBKDF2-HMAC-SHA256** pour les mots de passe, avec un sel aléatoire de 16 octets par compte et 600 000 itérations, la recommandation de l'OWASP. Un haché de mot de passe doit être lent exprès, pour qu'un attaquant ne puisse pas tester des milliards de mots de passe par seconde ; le sel rend différents les hachés de deux comptes qui ont le même mot de passe. Le calcul tourne dans un isolat (`compute`) pour que l'interface ne gèle pas. Dans le navigateur, où les comptes ne vivent qu'en mémoire le temps de la session, le coût est réduit à 100 000 itérations.
- **Migration sans perte** : les premières versions hachaient les mots de passe en SHA-256 sans sel. Ces comptes sont reconnus à la connexion et leur haché est recalculé en PBKDF2, sans toucher au schéma de la base.
- **Connexion qui ne révèle rien** : un seul message, « Email ou mot de passe incorrect », pour qu'on ne puisse pas savoir quels emails ont un compte. Les hachés sont comparés en temps constant. Un mot de passe doit faire au moins 8 caractères.
- **Singleton** pour `BaseDonnees` et `AuthService` : une seule instance partagée, état cohérent dans toute l'app.
- **Fallback mémoire pour le web** : `kIsWeb` détecte le navigateur et bascule sur une liste in-memory (SQLite natif n'existe pas sur web).

## Auteur

Projet réalisé dans le cadre du cours de Flutter — Licence 3.
