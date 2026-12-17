// Modèle StatusChange : une ligne de l'historique d'un bug.
// Une entrée est ajoutée à CHAQUE changement de statut.
class StatusChange {
  final String bugId; // le bug concerné
  final String status; // le nouveau statut
  final DateTime date; // quand
  final String comment; // pourquoi

  const StatusChange({
    required this.bugId,
    required this.status,
    required this.date,
    required this.comment,
  });
}
