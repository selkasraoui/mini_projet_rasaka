import 'package:flutter/foundation.dart';

import '../data/bug_constants.dart';
import '../data/demo_data.dart';
import '../models/bug.dart';
import '../models/status_change.dart';

// BugProvider : la "source de vérité" unique de l'application.
// Il garde les bugs, l'historique et les filtres EN MÉMOIRE,
// applique les règles métier, puis prévient les écrans avec notifyListeners().
class BugProvider extends ChangeNotifier {
  List<Bug> bugs = [];
  List<StatusChange> history = [];

  // Filtres de l'écran "Liste des anomalies"
  String search = '';
  String severityFilter = filterAll;
  String statusFilter = filterAll;

  int _nextNumber = 1; // sert à fabriquer BUG-007, BUG-008...

  // ---------- Chargement des données de démonstration ----------
  void loadDemoData() {
    bugs = demoBugs();
    history = demoHistory();
    _nextNumber = bugs.length + 1;
    notifyListeners();
  }

  // ---------- Compteurs du tableau de bord ----------
  // Ce sont des getters : ils sont RECALCULÉS à chaque affichage,
  // donc toujours à jour (création, changement de statut, réouverture...).
  int get totalCount => bugs.length;

  int countByStatus(String status) =>
      bugs.where((b) => b.status == status).length;

  int get criticalActiveCount => bugs
      .where((b) => b.severity == severityCritical && b.status != statusResolved)
      .length;

  // ---------- Liste filtrée ----------
  List<Bug> get filteredBugs {
    final text = search.trim().toLowerCase();
    final result = bugs.where((b) {
      final matchSeverity =
          severityFilter == filterAll || b.severity == severityFilter;
      final matchStatus = statusFilter == filterAll || b.status == statusFilter;
      final matchText = text.isEmpty ||
          b.title.toLowerCase().contains(text) ||
          b.module.toLowerCase().contains(text) ||
          b.id.toLowerCase().contains(text);
      return matchSeverity && matchStatus && matchText;
    }).toList();
    // Les plus récents en premier
    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  void setSearch(String value) {
    search = value;
    notifyListeners();
  }

  void setSeverityFilter(String value) {
    severityFilter = value;
    notifyListeners();
  }

  void setStatusFilter(String value) {
    statusFilter = value;
    notifyListeners();
  }

  void resetFilters() {
    search = '';
    severityFilter = filterAll;
    statusFilter = filterAll;
    notifyListeners();
  }

  // ---------- Lecture d'un bug et de son historique ----------
  Bug? findById(String id) {
    for (final b in bugs) {
      if (b.id == id) return b;
    }
    return null; // le bug a peut-être été supprimé
  }

  List<StatusChange> historyFor(String bugId) {
    final list = history.where((h) => h.bugId == bugId).toList();
    list.sort((a, b) => a.date.compareTo(b.date)); // du plus ancien au plus récent
    return list;
  }

  // ---------- Règle du cycle de vie ----------
  // ouvert -> en cours -> résolu ; un bug résolu peut être rouvert.
  String nextStatus(String current) {
    if (current == statusOpen) return statusInProgress;
    if (current == statusInProgress) return statusResolved;
    return statusOpen; // résolu -> ouvert (réouverture)
  }

  // ---------- CRUD ----------
  // Create : déclarer un bug (toujours "ouvert" au départ).
  Bug addBug({
    required String title,
    required String description,
    required String module,
    required String severity,
    required String steps,
  }) {
    // Règle métier vérifiée aussi ici (en plus du formulaire).
    if (title.trim().isEmpty || steps.trim().isEmpty) {
      throw Exception('Titre et étapes de reproduction obligatoires');
    }
    final now = DateTime.now();
    final bug = Bug(
      id: 'BUG-${_nextNumber.toString().padLeft(3, '0')}',
      title: title.trim(),
      description: description.trim(),
      module: module,
      severity: severity,
      status: statusOpen,
      steps: steps.trim(),
      createdAt: now,
    );
    _nextNumber++;
    bugs.add(bug);
    history.add(StatusChange(
      bugId: bug.id,
      status: statusOpen,
      date: now,
      comment: 'Signalement créé',
    ));
    notifyListeners();
    return bug;
  }

  // Update : modifier un signalement (le statut ne change pas ici).
  void updateBug(Bug updated) {
    if (updated.title.trim().isEmpty || updated.steps.trim().isEmpty) {
      throw Exception('Titre et étapes de reproduction obligatoires');
    }
    final index = bugs.indexWhere((b) => b.id == updated.id);
    if (index == -1) return;
    bugs[index] = updated;
    notifyListeners();
  }

  // Delete : supprimer un signalement et son historique.
  void deleteBug(String id) {
    bugs.removeWhere((b) => b.id == id);
    history.removeWhere((h) => h.bugId == id);
    notifyListeners();
  }

  // Traitement : passer au statut suivant + ajouter une ligne d'historique.
  void changeStatus(String bugId, String comment) {
    final bug = findById(bugId);
    if (bug == null) return;
    final newStatus = nextStatus(bug.status);
    bug.status = newStatus;
    history.add(StatusChange(
      bugId: bugId,
      status: newStatus,
      date: DateTime.now(),
      comment: comment.trim(),
    ));
    notifyListeners(); // tous les écrans (compteurs, liste, détail) se mettent à jour
  }
}
