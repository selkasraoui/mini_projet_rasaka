// Données de démonstration FICTIVES (aucune information réelle ou confidentielle).
// Logiciel fictif : "CampusApp", une application étudiante imaginaire.
import '../models/bug.dart';
import '../models/status_change.dart';
import 'bug_constants.dart';

List<Bug> demoBugs() {
  return [
    Bug(
      id: 'BUG-001',
      title: 'Le bouton "Payer" reste grisé',
      description: 'Impossible de valider le panier après avoir choisi une carte.',
      module: 'Paiement',
      severity: severityHigh,
      status: statusOpen,
      steps: '1. Ajouter un article au panier\n'
          '2. Choisir "Carte bancaire"\n'
          '3. Le bouton "Payer" ne devient jamais actif',
      createdAt: DateTime(2026, 12, 1, 9, 15),
    ),
    Bug(
      id: 'BUG-002',
      title: 'Photo de profil déformée',
      description: 'La photo apparaît étirée en largeur.',
      module: 'Profil',
      severity: severityLow,
      status: statusResolved,
      steps: '1. Ouvrir "Mon profil"\n'
          '2. Ajouter une photo verticale\n'
          '3. La photo est étirée',
      createdAt: DateTime(2026, 12, 2, 14, 30),
    ),
    Bug(
      id: 'BUG-003',
      title: 'Notifications reçues en double',
      description: 'Chaque rappel de cours arrive deux fois.',
      module: 'Notifications',
      severity: severityMedium,
      status: statusInProgress,
      steps: '1. Activer les rappels de cours\n'
          '2. Attendre le prochain rappel\n'
          '3. Deux notifications identiques s\'affichent',
      createdAt: DateTime(2026, 12, 4, 10, 0),
    ),
    Bug(
      id: 'BUG-004',
      title: 'L\'application se ferme pendant la recherche',
      description: 'Plantage dès qu\'on tape un caractère spécial.',
      module: 'Recherche',
      severity: severityCritical,
      status: statusInProgress,
      steps: '1. Ouvrir la recherche\n'
          '2. Taper "%"\n'
          '3. L\'application se ferme',
      createdAt: DateTime(2026, 12, 5, 16, 45),
    ),
    Bug(
      id: 'BUG-005',
      title: 'Faute d\'orthographe sur la page d\'inscription',
      description: '"Adresse e-mial" au lieu de "Adresse e-mail".',
      module: 'Inscription',
      severity: severityLow,
      status: statusOpen,
      steps: '1. Ouvrir la page d\'inscription\n'
          '2. Lire le libellé du deuxième champ',
      createdAt: DateTime(2026, 12, 8, 8, 20),
    ),
    Bug(
      id: 'BUG-006',
      title: 'Session expirée beaucoup trop vite',
      description: 'L\'utilisateur est déconnecté après 1 minute.',
      module: 'Connexion',
      severity: severityMedium,
      status: statusOpen,
      steps: '1. Se connecter avec un compte de test\n'
          '2. Attendre 1 minute sans rien faire\n'
          '3. Retour forcé à l\'écran de connexion',
      createdAt: DateTime(2026, 12, 10, 11, 5),
    ),
  ];
}

// Historique cohérent avec les statuts ci-dessus.
List<StatusChange> demoHistory() {
  return [
    StatusChange(bugId: 'BUG-001', status: statusOpen, date: DateTime(2026, 12, 1, 9, 15), comment: 'Signalement créé'),
    StatusChange(bugId: 'BUG-002', status: statusOpen, date: DateTime(2026, 12, 2, 14, 30), comment: 'Signalement créé'),
    StatusChange(bugId: 'BUG-002', status: statusInProgress, date: DateTime(2026, 12, 3, 9, 0), comment: 'Analyse du redimensionnement des images'),
    StatusChange(bugId: 'BUG-002', status: statusResolved, date: DateTime(2026, 12, 3, 17, 10), comment: 'Ratio de l\'image conservé'),
    StatusChange(bugId: 'BUG-003', status: statusOpen, date: DateTime(2026, 12, 4, 10, 0), comment: 'Signalement créé'),
    StatusChange(bugId: 'BUG-003', status: statusInProgress, date: DateTime(2026, 12, 6, 13, 30), comment: 'Doublon trouvé dans le planificateur'),
    StatusChange(bugId: 'BUG-004', status: statusOpen, date: DateTime(2026, 12, 5, 16, 45), comment: 'Signalement créé'),
    StatusChange(bugId: 'BUG-004', status: statusInProgress, date: DateTime(2026, 12, 5, 17, 0), comment: 'Priorité maximale : correction en cours'),
    StatusChange(bugId: 'BUG-005', status: statusOpen, date: DateTime(2026, 12, 8, 8, 20), comment: 'Signalement créé'),
    StatusChange(bugId: 'BUG-006', status: statusOpen, date: DateTime(2026, 12, 10, 11, 5), comment: 'Signalement créé'),
  ];
}
