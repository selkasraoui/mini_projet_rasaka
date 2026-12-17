# 🐞 Coccinelle — Livrables du mini-projet 02

Sommaire :
1. Explication simple (avec un exemple de la vie réelle)
2. Script de démonstration (5 à 7 minutes)
3. Captures d'écran à prendre
4. Présentation courte des choix
5. Répartition du travail (1 membre)
6. Choix faits « au plus simple » et notions hors cours
7. Questions probables du professeur et réponses modèles

---

## 1. Explication simple

### L'idée en une image : le carnet de pannes d'un garage 🚗

Imagine un garage :
- Un client arrive : « Ma voiture fait un bruit quand je freine. » Le garagiste remplit une **fiche**
  (titre, description, partie concernée = *freins*, gravité, *comment reproduire le bruit*).
  👉 C'est le **formulaire de signalement**.
- Sur la fiche, il y a la **gravité** (un rétroviseur rayé = faible ; des freins qui lâchent = critique)
  et l'**avancement** (en attente, en réparation, réparé). Ce sont deux choses différentes :
  une panne critique peut être déjà réparée, une rayure peut attendre des semaines.
  👉 C'est la règle **gravité ≠ statut**.
- Au mur, un **tableau** indique : 4 en attente, 2 en réparation, 10 réparées.
  👉 C'est le **tableau de bord**.
- Chaque fois que la voiture change d'étape, on écrit une ligne dans le carnet :
  « 12/12 à 9h : passage en réparation — plaquettes commandées ».
  👉 C'est l'**historique** (`StatusChange`).
- Si le client revient deux jours après parce que le bruit est revenu, on **rouvre** la fiche,
  et le tableau au mur doit montrer une voiture « en attente » de plus.
  👉 C'est la **réouverture qui actualise les compteurs**.

Dans l'application, le garage s'appelle *CampusApp* (un logiciel imaginaire), les voitures sont
des **bugs**, et le garagiste est un **développeur** ou un **testeur**.

### Comment le code est organisé (et pourquoi)

| Dossier | Rôle | Dans le garage |
|---|---|---|
| `models/` | La forme des données : `Bug` et `StatusChange` | Le modèle de fiche vierge |
| `data/` | Les valeurs fixes (gravités, statuts, modules) et 6 bugs de démonstration | Les fiches déjà remplies au début de la journée |
| `providers/` | `BugProvider` : garde toutes les fiches **en mémoire** et applique les règles | Le chef d'atelier : lui seul modifie les fiches, puis il prévient tout le monde |
| `screens/` | Les 5 écrans | Les pièces du garage (accueil, mur des fiches, bureau…) |
| `widgets/` | Les petits morceaux réutilisables (carte, pastille, tuile…) | Les tampons et étiquettes de couleur |

### Le chemin d'une action (exemple : passer un bug « en cours »)

1. Dans l'écran **Traitement**, tu écris un commentaire et tu appuies sur le bouton.
2. Le bouton appelle `context.read<BugProvider>().changeStatus(id, commentaire)`
   (**read** = « je demande une action »).
3. Le provider vérifie le cycle (`nextStatus` : ouvert → en cours), change le statut,
   ajoute une ligne `StatusChange` à l'historique, puis appelle **`notifyListeners()`**.
4. Tous les écrans qui ont fait **`context.watch<BugProvider>()`** (« je regarde le provider »)
   se redessinent tout seuls : le détail montre la nouvelle ligne d'historique, la liste montre
   la nouvelle pastille, le tableau de bord recalcule ses compteurs.

C'est exactement le schéma du cours (diapo 23) : **Service / Provider / Widgets**. Ici, il n'y a
pas de service réseau, puisque les données sont en mémoire.

### Pourquoi les compteurs sont toujours justes

Les compteurs ne sont **pas** des variables qu'on augmente ou diminue à la main (on risquerait
de les oublier). Ce sont des **getters** recalculés à chaque affichage :

```dart
int countByStatus(String status) => bugs.where((b) => b.status == status).length;
```

Comme dans le cours (`favoritesCount`, diapo 63), on compte à partir de la liste. Résultat :
création, suppression, changement de statut ou réouverture, le chiffre est toujours juste.

---

## 2. Script de démonstration (≈ 6 minutes)

> Avant de commencer : lancer `flutter run` sur le téléphone ou l'émulateur et laisser
> l'application ouverte sur le tableau de bord. Les données de démo sont rechargées à chaque lancement.
> Valeurs de départ : **Total 6, Ouverts 3, En cours 2, Résolus 1**, et 1 bug critique actif.

| Temps | Étape | Ce que tu fais | Ce que tu dis |
|---|---|---|---|
| 0:00 – 0:40 | **Présentation** | Montrer le tableau de bord | « Coccinelle est un outil de suivi des bugs pour un logiciel fictif, CampusApp. Ici, les compteurs par statut et un bandeau rouge pour les bugs critiques non résolus. Les données sont en mémoire, gérées par un Provider. » |
| 0:40 – 1:40 | **Saisie + validation** | Appuyer sur **Signaler**, puis directement sur **Signaler le bug** sans rien remplir | « Le titre et les étapes de reproduction sont obligatoires : le formulaire refuse et affiche les erreurs en rouge. » |
| 1:40 – 2:30 | **Saisie correcte** | Titre : `Crash au clic sur "Se connecter"` · Module : **Connexion** · Gravité : **critique** · Étapes : `1. Ouvrir l'app  2. Laisser le mot de passe vide  3. Cliquer sur Se connecter` → **Signaler le bug** | « Message de confirmation. Retour au tableau de bord : Total passe à 7, Ouverts à 4, et le bandeau indique 2 bugs critiques. » |
| 2:30 – 3:10 | **Filtrage** | Toucher le **bandeau rouge** (ou : Anomalies → filtre Gravité = critique) | « Le filtre critique n'affiche que les bugs critiques : BUG-004 et notre BUG-007. Gravité et statut sont deux filtres indépendants. » Montrer aussi la recherche : taper `connexion`. |
| 3:10 – 4:30 | **Traitement métier** | Ouvrir BUG-007 → **Traiter ce bug** → essayer de valider sans commentaire (refus) → commentaire `Prise en charge par l'équipe login` → **Passer "en cours"**. Puis à nouveau **Traiter** → `Contrôle du mot de passe ajouté` → **Marquer "résolu"** | « Chaque changement de statut est tracé : l'historique passe de 1 à 2 puis à 3 lignes, avec la date et le commentaire. Le cycle est imposé : impossible de sauter d'étape. » |
| 4:30 – 5:20 | **Réouverture + état mis à jour** | Retour au tableau de bord (noter : Ouverts 3, Résolus 2). Revenir sur BUG-007 → Traiter → `Le défaut réapparaît sur Android 14` → **Rouvrir le bug** → retour au tableau de bord | « Un bug résolu peut être rouvert si le défaut réapparaît. Les compteurs se mettent à jour : Ouverts 4, Résolus 1. » |
| 5:20 – 6:10 | **Modification + suppression** | Sur BUG-007 : ✏️ changer le titre → Enregistrer. Puis 🗑️ → **Annuler** (rien ne change) → 🗑️ → **Supprimer** | « On peut modifier un signalement. Le statut, lui, ne se modifie que par le traitement, pour garder l'historique. La suppression demande une confirmation. » |
| 6:10 – 6:40 | **Liste vide + bonus** | Dans la liste, chercher `zzz` → message « Aucun bug ne correspond » → **Effacer les filtres**. Tableau de bord → icône 📄 **Rapport** | « Les listes vides affichent un message clair. En bonus, un rapport texte copiable. » |
| 6:40 – 7:00 | **Conclusion** | — | « Navigator pour la navigation, ListView.builder et GridView.builder pour les listes, Provider/ChangeNotifier pour l'état partagé, Form et validator pour les saisies. Les 4 tests de validation sont automatisés avec `flutter test`. » |

---

## 3. Captures d'écran à prendre

Ordre conseillé, en suivant le script ci-dessus :

1. **Tableau de bord** au démarrage (compteurs 6 / 3 / 2 / 1, bandeau rouge).
2. **Liste des anomalies** complète (cartes colorées par gravité).
3. **Formulaire vide refusé** : les messages « Le titre est obligatoire » et « Les étapes… ».
4. **Formulaire rempli** : module Connexion, gravité critique (liste déroulante ouverte si possible).
5. **SnackBar de confirmation** « 🐞 BUG-007 signalé, merci ! » et le tableau de bord à 7.
6. **Liste filtrée « critique »**, avec le filtre visible.
7. **Écran Traitement** (ouvert → en cours) avec le commentaire.
8. **Détail avec l'historique** complet (3 ou 4 lignes après la réouverture).
9. **Tableau de bord après la réouverture** (compteurs mis à jour).
10. **Boîte de confirmation de suppression**.
11. **Liste vide** : « Aucun bug ne correspond » (ou « Aucune coccinelle ici ! »).
12. *(Bonus)* **Rapport de bugs**.

Astuce : sur l'émulateur, utiliser l'icône 📷 de la barre latérale. Sur téléphone :
Marche + Volume bas, ou `flutter screenshot` depuis le terminal pendant que l'application tourne.

---

## 4. Présentation courte des choix

**Widgets**
- Structure : `Scaffold`, `AppBar`, `Column`, `Row`, `Padding`, `Card`, `ListTile`, `Wrap`.
- Listes : **`ListView.builder`** pour les anomalies, car il ne construit que les cartes visibles.
  **`GridView.builder`** pour les 4 tuiles du tableau de bord.
- Saisie : `Form` + `GlobalKey<FormState>` + `TextFormField` avec `validator`, `TextEditingController`
  libérés dans `dispose()`, comme en séance 10. `DropdownButton` pour le module, la gravité et les filtres.
- Retours à l'utilisateur : `SnackBar` (confirmation), `AlertDialog` (suppression), `EmptyMessage`
  (listes vides).
- Widgets maison réutilisables : `Pill` (pastille couleur + icône), `BugCard`, `CounterTile`,
  `SectionCard`.

**Navigation**
- **`Navigator.push(context, MaterialPageRoute(...))`** pour ouvrir un écran, et `Navigator.pop`
  pour revenir. On passe l'**id** du bug (pas l'objet) au détail et au traitement : l'écran relit le
  bug dans le provider, il est donc toujours à jour, et il gère le cas « bug supprimé ».

**Modèles**
- `Bug(id, title, description, module, severity, status, steps, createdAt)` : propriétés `final`
  et constructeur `required`, comme `TeachingModule` dans le cours. Seul `status` est modifiable,
  car c'est la seule donnée qui évolue.
- `StatusChange(bugId, status, date, comment)` : une ligne d'historique, entièrement `final`.
- Gravités, statuts et modules : des **String constantes** dans un seul fichier (`bug_constants.dart`).
- Pas de `fromJson` / `toJson` : il n'y a ni serveur ni stockage (données en mémoire).

**Gestion d'état**
- Un seul **`BugProvider extends ChangeNotifier`**, créé dans `main()` avec
  `ChangeNotifierProvider(create: (_) => BugProvider()..loadDemoData())`, comme `ModulesProvider` en séance 9.
- `context.watch` pour **afficher**, `context.read` pour **agir** (diapo 28).
- Les règles métier sont dans le provider, pas dans les écrans : cycle des statuts, champs
  obligatoires, historique automatique.
- Compteurs et liste filtrée = **getters calculés** : aucun risque de décalage.

---

## 5. Répartition du travail (groupe de 1 membre)

Travail individuel, organisé en 5 étapes, une par jour par exemple :

| Étape | Contenu | Livrable |
|---|---|---|
| 1 | Modèles + constantes + données de démo | `models/`, `data/` |
| 2 | Provider (CRUD, cycle, historique, filtres, compteurs) | `providers/bug_provider.dart` |
| 3 | Liste, détail, navigation, widgets | `bug_list_screen`, `bug_detail_screen`, `widgets/` |
| 4 | Formulaire + validations + traitement | `bug_form_screen`, `status_screen` |
| 5 | Tableau de bord, tests, README, captures, répétition de la démo | `dashboard_screen`, `test/`, `README.md` |

---

## 6. Choix faits « au plus simple » et notions hors cours

Notions utilisées qui **ne figurent pas** dans les diapos des séances 9–11, mais qui sont
indispensables ou exigées (Flutter de base, sans package) :
`Navigator` / `MaterialPageRoute` (exigé), `GridView.builder` (exigé), `AppBar`, `Card`, `Row`,
`Wrap`, `DropdownButton`, `AlertDialog` + `showDialog`, `SnackBar`, `FloatingActionButton`, `InkWell`.
Le bonus utilise en plus `Clipboard` (inclus dans Flutter).

Décisions prises :
- **Cycle strict** : un seul « statut suivant » possible (ouvert → en cours → résolu → ouvert).
  Pas de retour arrière « en cours → ouvert », ni de saut « ouvert → résolu ».
- **Commentaire obligatoire** à chaque changement de statut, pour que la traçabilité soit utile.
- **Statut non modifiable dans le formulaire** : sinon on pourrait le changer sans historique.
- La **création** ajoute une première ligne d'historique (« Signalement créé »). Une **modification**
  du texte n'ajoute pas de ligne (l'énoncé ne parle que des changements de statut).
- `status` est le seul champ non `final` de `Bug` : plus simple qu'une méthode `copyWith`
  (absente du cours).
- Les **filtres** sont gardés dans le provider. Ainsi, toucher une tuile du tableau de bord ouvre la
  liste déjà filtrée.
- Les **dates** sont formatées à la main (`05/12/2026 à 09:30`), sans le package `intl`.
- **Bonus** : rapport texte copiable (pas de fichier PDF/CSV, qui demanderait des packages).
- **Import** : `package:flutter/material.dart`, comme dans le cours. Sur Flutter 3.50 (installé sur
  cette machine), cet import est marqué *obsolète* au profit de `package:material_ui/material_ui.dart`.
  Il fonctionne parfaitement ; `flutter analyze` affiche seulement des *infos* (aucune erreur, aucun
  warning). Ce choix garde le code identique au cours et compatible avec une version plus ancienne
  de Flutter, par exemple en salle de TP.
- **Tests** : `flutter_test` n'est pas dans les diapos, mais l'énoncé demande des « tests de
  validation ». Ils sont donc automatisés (8 tests). Tu peux aussi les faire à la main avec le script de démo.

---

## 7. Questions probables du professeur (et réponses modèles)

**Q1. Quelle est la différence entre gravité et statut ?**
La gravité mesure l'impact du défaut (faible → critique) et ne change pas avec le traitement.
Le statut mesure l'avancement (ouvert → en cours → résolu). Un bug critique peut être résolu, et
un bug faible peut rester ouvert longtemps.

**Q2. Pourquoi Provider plutôt que `setState` partout ?**
`setState` ne met à jour que l'écran où il est appelé. Ici, un changement de statut doit mettre à
jour le détail, la liste **et** le tableau de bord. Le provider est une source de vérité unique :
`notifyListeners()` prévient tous les écrans qui font `watch`.

**Q3. Quelle est la différence entre `context.watch` et `context.read` ?**
`watch` abonne le widget : il se reconstruit à chaque `notifyListeners()`. On l'utilise dans
`build` pour afficher. `read` lit le provider une seule fois, sans abonnement. On l'utilise dans
un `onPressed` pour déclencher une action.

**Q4. Comment les compteurs restent-ils à jour après une réouverture ?**
Ce sont des getters (`countByStatus`) recalculés à partir de la liste à chaque `build`. Après
`changeStatus`, `notifyListeners()` redessine le tableau de bord, qui recompte.

**Q5. Pourquoi `ListView.builder` et pas `ListView(children: ...)` ?**
`builder` construit les éléments à la demande, seulement ceux qui sont visibles. C'est plus efficace
pour une liste longue ou de taille inconnue.

**Q6. Que renvoie un `validator` ?**
Un message d'erreur (String) si la valeur est invalide, sinon `null`.
`formKey.currentState!.validate()` exécute tous les validators et renvoie `true` seulement si
tous renvoient `null`.

**Q7. Pourquoi appeler `dispose()` sur les `TextEditingController` ?**
Pour libérer la mémoire quand l'écran est fermé. Sinon, les contrôleurs restent en mémoire (fuite).

**Q8. Pourquoi passer l'id du bug à l'écran Détail plutôt que l'objet ?**
L'écran relit le bug dans le provider à chaque `build` : il affiche donc toujours la version à
jour (après modification ou traitement), et il peut afficher « Bug introuvable » s'il a été supprimé.

**Q9. Que se passe-t-il si on ferme l'application ?**
Tout revient aux données de démonstration : l'énoncé demande des données en mémoire. Pour
conserver les données, on utiliserait SQLite (séance 11) : une table `bugs` et une table
`status_changes`, avec `toJson` / `fromJson`.

**Q10. Pourquoi `if (!context.mounted) return;` après le `await showDialog` ?**
Pendant que la boîte de dialogue est ouverte, l'écran a pu être fermé. Utiliser un `context`
qui n'existe plus provoquerait une erreur, donc on vérifie d'abord.

**Q11. Comment empêchez-vous de passer directement de « ouvert » à « résolu » ?**
L'écran Traitement ne propose pas de choix libre : il applique `nextStatus()` du provider, qui
renvoie l'unique étape suivante autorisée.

**Q12. Où sont les règles métier : dans les écrans ou dans le provider ?**
Dans le provider (`addBug`, `changeStatus`, `nextStatus`). Les écrans affichent et transmettent
les actions. Le provider vérifie même le titre et les étapes une seconde fois : la règle tient
même si un autre écran l'appelait.
