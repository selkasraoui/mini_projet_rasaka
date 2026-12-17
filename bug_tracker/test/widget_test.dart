// Tests de validation demandés par l'énoncé (lancer : flutter test).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bug_tracker/data/bug_constants.dart';
import 'package:bug_tracker/main.dart';
import 'package:bug_tracker/providers/bug_provider.dart';
import 'package:bug_tracker/screens/bug_form_screen.dart';

// Lance l'application avec un provider qu'on garde sous la main.
Future<BugProvider> pumpApp(WidgetTester tester, {Widget? home}) async {
  // Écran de test de la taille d'un téléphone (portrait).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  final provider = BugProvider()..loadDemoData();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: home == null
          ? const CoccinelleApp()
          : MaterialApp(home: home),
    ),
  );
  return provider;
}

void main() {
  // ---------- Test 1 : titre et étapes obligatoires ----------
  testWidgets('Un formulaire sans titre ou sans étapes est refusé',
      (tester) async {
    final p = await pumpApp(tester, home: const BugFormScreen());
    final before = p.totalCount;

    // On clique sur "Signaler" sans rien remplir
    await tester.ensureVisible(find.text('Signaler le bug'));
    await tester.tap(find.text('Signaler le bug'));
    await tester.pump();

    expect(find.text('Le titre est obligatoire'), findsOneWidget);
    expect(find.text('Les étapes de reproduction sont obligatoires'),
        findsOneWidget);
    expect(p.totalCount, before); // aucun bug ajouté

    // Titre rempli mais pas d'étapes : toujours refusé
    await tester.enterText(find.byType(TextFormField).first, 'Crash login');
    await tester.ensureVisible(find.text('Signaler le bug'));
    await tester.tap(find.text('Signaler le bug'));
    await tester.pump();
    expect(find.text('Les étapes de reproduction sont obligatoires'),
        findsOneWidget);
    expect(p.totalCount, before);
  });

  test('Le provider refuse aussi un bug sans titre ou sans étapes', () {
    final p = BugProvider()..loadDemoData();
    expect(
      () => p.addBug(title: '  ', description: '', module: 'Connexion',
          severity: severityLow, steps: '1. ...'),
      throwsException,
    );
    expect(
      () => p.addBug(title: 'Bug', description: '', module: 'Connexion',
          severity: severityLow, steps: ''),
      throwsException,
    );
  });

  // ---------- Test 2 : filtre critique ----------
  test('Le filtre "critique" montre uniquement les bugs critiques', () {
    final p = BugProvider()..loadDemoData();
    p.addBug(title: 'Crash à la connexion', description: '',
        module: 'Connexion', severity: severityCritical, steps: '1. Se connecter');
    p.setSeverityFilter(severityCritical);

    expect(p.filteredBugs, isNotEmpty);
    expect(p.filteredBugs.every((b) => b.severity == severityCritical), isTrue);
    expect(p.filteredBugs.length,
        p.bugs.where((b) => b.severity == severityCritical).length);
  });

  // ---------- Test 3 : historique ----------
  test('Chaque changement de statut ajoute une ligne à l\'historique', () {
    final p = BugProvider()..loadDemoData();
    final bug = p.addBug(title: 'Crash à la connexion', description: '',
        module: 'Connexion', severity: severityCritical, steps: '1. Se connecter');
    expect(p.historyFor(bug.id).length, 1); // création

    p.changeStatus(bug.id, 'Prise en charge');
    expect(bug.status, statusInProgress);
    expect(p.historyFor(bug.id).length, 2);

    p.changeStatus(bug.id, 'Corrigé');
    expect(bug.status, statusResolved);
    expect(p.historyFor(bug.id).length, 3);
    expect(p.historyFor(bug.id).last.comment, 'Corrigé');
  });

  // ---------- Test 4 : réouverture et compteurs ----------
  test('La réouverture actualise les compteurs', () {
    final p = BugProvider()..loadDemoData();
    final bug = p.addBug(title: 'Crash à la connexion', description: '',
        module: 'Connexion', severity: severityCritical, steps: '1. Se connecter');
    p.changeStatus(bug.id, 'En cours');
    p.changeStatus(bug.id, 'Résolu');

    final openBefore = p.countByStatus(statusOpen);
    final resolvedBefore = p.countByStatus(statusResolved);

    p.changeStatus(bug.id, 'Le défaut réapparaît'); // réouverture
    expect(bug.status, statusOpen);
    expect(p.countByStatus(statusOpen), openBefore + 1);
    expect(p.countByStatus(statusResolved), resolvedBefore - 1);
  });

  // ---------- Test d'interface : le tableau de bord se met à jour ----------
  testWidgets('Le tableau de bord affiche et actualise les compteurs',
      (tester) async {
    final p = await pumpApp(tester);
    expect(find.text('Ouverts'), findsOneWidget);
    expect(find.text('${p.totalCount}'), findsWidgets);

    p.addBug(title: 'Nouveau', description: '', module: 'Connexion',
        severity: severityLow, steps: '1. ...');
    await tester.pump();
    expect(find.text('${p.totalCount}'), findsWidgets);
  });
}
