// Modèle Bug : une anomalie signalée par un testeur ou un développeur.
class Bug {
  final String id; // ex : BUG-007
  final String title; // obligatoire
  final String description; // facultative
  final String module; // ex : Connexion
  final String severity; // faible, moyenne, haute, critique
  final String steps; // étapes de reproduction (obligatoires)
  final DateTime createdAt;

  // Le statut n'est pas "final" : c'est la seule information qui change
  // pendant la vie du bug (ouvert -> en cours -> résolu).
  String status;

  Bug({
    required this.id,
    required this.title,
    required this.description,
    required this.module,
    required this.severity,
    required this.status,
    required this.steps,
    required this.createdAt,
  });
}
