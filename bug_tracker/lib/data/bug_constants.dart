// Toutes les valeurs "texte" de l'application sont regroupées ici.
// Règle métier : la GRAVITÉ (importance du défaut) et le STATUT
// (avancement du traitement) sont deux notions différentes.

// ---------- Gravités ----------
const String severityLow = 'faible';
const String severityMedium = 'moyenne';
const String severityHigh = 'haute';
const String severityCritical = 'critique';

const List<String> severities = [
  severityLow,
  severityMedium,
  severityHigh,
  severityCritical,
];

// ---------- Statuts ----------
const String statusOpen = 'ouvert';
const String statusInProgress = 'en cours';
const String statusResolved = 'résolu';

const List<String> statuses = [
  statusOpen,
  statusInProgress,
  statusResolved,
];

// Valeur spéciale des listes déroulantes de filtre : "pas de filtre".
const String filterAll = 'tous';

// ---------- Modules du logiciel fictif ----------
const List<String> appModules = [
  'Connexion',
  'Inscription',
  'Profil',
  'Paiement',
  'Recherche',
  'Notifications',
];
