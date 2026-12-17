# 🐞 Coccinelle — BugTracker Flutter

Mini-projet 02 — Développement mobile multiplateforme — Filière GINF (ENIAD Berkane, 2026–2027).

**Coccinelle** permet aux développeurs et aux testeurs d'un logiciel fictif (*CampusApp*)
de **signaler**, **filtrer** et **suivre** les anomalies (bugs) jusqu'à leur résolution.

> Données **en mémoire uniquement** : pas de serveur, pas d'API, pas de base de données.
> Les données de démonstration sont fictives et sont rechargées à chaque lancement.

---

## 1. Installation

Prérequis : Flutter installé (`flutter doctor` doit être vert pour Android), plus un téléphone
Android (débogage USB activé) ou un émulateur Android Studio.

```bash
cd bug_tracker
flutter pub get        # télécharge le seul package : provider
```

## 2. Lancement

```bash
flutter devices        # vérifier que le téléphone / l'émulateur est détecté
flutter run            # compile et lance l'application
```

Autres commandes utiles :

```bash
flutter test           # lance les tests de validation (8 tests)
flutter analyze        # vérifie le code
flutter build apk      # fabrique un APK installable
```

## 3. Écrans

| # | Écran | Fichier | Contenu |
|---|-------|---------|---------|
| 1 | Tableau de bord | `screens/dashboard_screen.dart` | Compteurs Total / Ouverts / En cours / Résolus (GridView.builder), bandeau des bugs critiques actifs |
| 2 | Liste des anomalies | `screens/bug_list_screen.dart` | Recherche, filtres gravité + statut (DropdownButton), ListView.builder, messages de liste vide |
| 3 | Détail | `screens/bug_detail_screen.dart` | Description, étapes, historique, boutons Modifier / Supprimer (avec confirmation) |
| 4 | Formulaire | `screens/bug_form_screen.dart` | Titre*, description, module, gravité, étapes* (création **et** modification) |
| 5 | Traitement | `screens/status_screen.dart` | Statut actuel → nouveau statut, commentaire obligatoire |
| + | Rapport (bonus) | `screens/report_screen.dart` | Rapport texte copiable dans le presse-papiers |

## 4. Règles métier

1. **Gravité ≠ statut.** La gravité dit *à quel point c'est grave* (faible, moyenne, haute, critique).
   Le statut dit *où en est le traitement* (ouvert, en cours, résolu).
2. **Cycle de vie imposé** : `ouvert → en cours → résolu`, et un bug **résolu peut être rouvert**
   (`résolu → ouvert`) si le défaut réapparaît. On ne peut pas sauter d'étape.
3. Le **titre** et les **étapes de reproduction** sont **obligatoires** (vérifiés dans le formulaire
   *et* dans le provider).
4. Un nouveau bug est toujours créé avec le statut **ouvert**, plus une première ligne d'historique.
5. **Chaque changement de statut ajoute une entrée d'historique** (date + commentaire obligatoire).
6. Le statut **ne se modifie pas** dans le formulaire « Modifier » : uniquement dans l'écran
   Traitement, pour que l'historique reste complet.
7. La **suppression** demande une confirmation et efface aussi l'historique du bug.
8. Les **compteurs** sont calculés à chaque affichage : ils se mettent à jour après chaque création,
   suppression, changement de statut **et réouverture**.

## 5. Organisation du code

```
lib/
├── main.dart                  # ChangeNotifierProvider + MaterialApp
├── models/
│   ├── bug.dart               # Bug(id, title, description, module, severity, status, steps, createdAt)
│   └── status_change.dart     # StatusChange(bugId, status, date, comment)
├── data/
│   ├── bug_constants.dart     # gravités, statuts, modules (String constantes)
│   └── demo_data.dart         # 6 bugs fictifs + leur historique
├── providers/
│   └── bug_provider.dart      # état partagé + règles métier (ChangeNotifier)
├── screens/                   # les 5 écrans + le rapport bonus
└── widgets/                   # Pill, BugCard, CounterTile, EmptyMessage, SectionCard, app_style
test/
├── widget_test.dart           # les 4 tests de validation de l'énoncé
└── scenario_test.dart         # le scénario complet, joué dans l'interface
```

## 6. Tests de validation (`flutter test`)

| Test de l'énoncé | Où |
|---|---|
| Un formulaire sans titre ou sans étapes est refusé | `widget_test.dart` (interface + provider) |
| Le filtre « critique » montre uniquement les bugs critiques | `widget_test.dart` + `scenario_test.dart` |
| Chaque changement de statut ajoute une ligne à l'historique | `widget_test.dart` + `scenario_test.dart` |
| La réouverture actualise les compteurs | `widget_test.dart` + `scenario_test.dart` |
