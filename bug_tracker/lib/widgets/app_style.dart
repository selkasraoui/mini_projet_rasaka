import 'package:flutter/material.dart';

import '../data/bug_constants.dart';

// Palette "Coccinelle" 🐞 : rouge coccinelle, fond crème, cartes blanches.
class AppColors {
  static const Color ladybug = Color(0xFFD7263D); // couleur principale
  static const Color cream = Color(0xFFFFF8F0); // fond des écrans
  static const Color ink = Color(0xFF2B2D42); // texte foncé
  static const Color grey = Color(0xFF6C757D); // texte secondaire

  // Gravités
  static const Color low = Color(0xFF43AA8B); // vert
  static const Color medium = Color(0xFFE09F00); // jaune/ambre
  static const Color high = Color(0xFFF3722C); // orange
  static const Color critical = Color(0xFFD7263D); // rouge

  // Statuts
  static const Color open = Color(0xFF277DA1); // bleu
  static const Color inProgress = Color(0xFF7B2CBF); // violet
  static const Color resolved = Color(0xFF2E9E5B); // vert
}

// ---------- Couleur et icône de chaque gravité ----------
Color severityColor(String severity) {
  switch (severity) {
    case severityLow:
      return AppColors.low;
    case severityMedium:
      return AppColors.medium;
    case severityHigh:
      return AppColors.high;
    default:
      return AppColors.critical;
  }
}

IconData severityIcon(String severity) {
  switch (severity) {
    case severityLow:
      return Icons.bug_report;
    case severityMedium:
      return Icons.warning_amber;
    case severityHigh:
      return Icons.priority_high;
    default:
      return Icons.local_fire_department;
  }
}

// ---------- Couleur et icône de chaque statut ----------
Color statusColor(String status) {
  switch (status) {
    case statusOpen:
      return AppColors.open;
    case statusInProgress:
      return AppColors.inProgress;
    default:
      return AppColors.resolved;
  }
}

IconData statusIcon(String status) {
  switch (status) {
    case statusOpen:
      return Icons.radio_button_unchecked;
    case statusInProgress:
      return Icons.autorenew;
    default:
      return Icons.check_circle;
  }
}

// ---------- Date au format 05/12/2026 à 09:30 (sans package) ----------
String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} à ${two(d.hour)}:${two(d.minute)}';
}
