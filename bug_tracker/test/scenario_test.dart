// Scénario complet de l'énoncé, joué dans l'interface (lancer : flutter test).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bug_tracker/data/bug_constants.dart';
import 'package:bug_tracker/main.dart';
import 'package:bug_tracker/providers/bug_provider.dart';

void main() {
  testWidgets('Scénario : déclarer, filtrer, traiter, rouvrir, supprimer',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final p = BugProvider()..loadDemoData();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: p,
      child: const CoccinelleApp(),
    ));
    final openBefore = p.countByStatus(statusOpen);

    // 1. Déclarer un bug dans le module Connexion
    await tester.tap(find.text('Signaler'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Titre *'),
        'Crash au clic sur "Se connecter"');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Étapes de reproduction *'),
        '1. Ouvrir l\'app\n2. Mot de passe vide\n3. Cliquer');

    // 2. Choisir la gravité "critique"
    await tester.tap(find.text(severityMedium));
    await tester.pumpAndSettle();
    await tester.tap(find.text(severityCritical).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signaler le bug'));
    await tester.pumpAndSettle();

    expect(p.countByStatus(statusOpen), openBefore + 1);
    final bug = p.bugs.last;
    expect(bug.module, 'Connexion');
    expect(bug.severity, severityCritical);

    // 3. Filtrer les anomalies critiques via le bandeau du tableau de bord
    await tester.tap(find.textContaining('critique(s) non résolu(s)'));
    await tester.pumpAndSettle();
    expect(p.severityFilter, severityCritical);
    expect(find.text('Crash au clic sur "Se connecter"'), findsOneWidget);
    expect(find.text('Notifications reçues en double'), findsNothing); // moyenne

    // 4. Ouvrir le détail puis passer "en cours"
    await tester.tap(find.text('Crash au clic sur "Se connecter"'));
    await tester.pumpAndSettle();
    expect(find.text('Historique (1)'), findsOneWidget);

    Future<void> treat(String comment) async {
      await tester.ensureVisible(find.text('Traiter ce bug'));
      await tester.tap(find.text('Traiter ce bug'));
      await tester.pumpAndSettle();
      // Commentaire vide refusé
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(find.textContaining('commentaire est obligatoire'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), comment);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
    }

    await treat('Prise en charge');
    expect(bug.status, statusInProgress);
    expect(find.text('Historique (2)'), findsOneWidget);

    // ... puis "résolu"
    await treat('Contrôle du mot de passe ajouté');
    expect(bug.status, statusResolved);
    expect(find.text('Historique (3)'), findsOneWidget);
    expect(p.countByStatus(statusOpen), openBefore);

    // Réouverture : le compteur des ouverts remonte
    await treat('Le défaut réapparaît sur Android 14');
    expect(bug.status, statusOpen);
    expect(find.text('Historique (4)'), findsOneWidget);
    expect(p.countByStatus(statusOpen), openBefore + 1);

    // Modifier le signalement
    await tester.tap(find.byTooltip('Modifier'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Titre *'),
        'Crash à la connexion (mot de passe vide)');
    await tester.ensureVisible(find.text('Enregistrer les modifications'));
    await tester.tap(find.text('Enregistrer les modifications'));
    await tester.pumpAndSettle();
    expect(find.text('Crash à la connexion (mot de passe vide)'), findsOneWidget);
    expect(bug.status, statusOpen); // le statut n'a pas changé

    // Supprimer : "Annuler" ne supprime rien, "Supprimer" oui
    final total = p.totalCount;
    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(p.totalCount, total);

    await tester.tap(find.byTooltip('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Supprimer'));
    await tester.pumpAndSettle();
    expect(p.totalCount, total - 1);

    // De retour sur la liste filtrée "critique" : seul BUG-004 reste
    expect(find.text('L\'application se ferme pendant la recherche'),
        findsOneWidget);

    // Recherche sans résultat -> message de liste vide
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun bug ne correspond'), findsOneWidget);
    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();
    expect(p.filteredBugs.length, p.totalCount);

    // Bonus : rapport
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rapport de bugs'));
    await tester.pumpAndSettle();
    expect(find.textContaining('RAPPORT DE BUGS'), findsOneWidget);
  });

  testWidgets('Liste vide : message sympathique', (tester) async {
    final p = BugProvider(); // aucune donnée
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: p,
      child: const CoccinelleApp(),
    ));
    await tester.tap(find.text('Anomalies'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune coccinelle ici !'), findsOneWidget);
  });
}
