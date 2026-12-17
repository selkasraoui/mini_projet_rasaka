import 'package:flutter/material.dart';

import 'app_style.dart';

// Petite "pastille" colorée avec une icône et un texte.
class Pill extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const Pill({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
  });

  // Raccourcis pour ne pas répéter la couleur et l'icône partout.
  factory Pill.severity(String severity) => Pill(
        label: severity,
        color: severityColor(severity),
        icon: severityIcon(severity),
      );

  factory Pill.status(String status) => Pill(
        label: status,
        color: statusColor(status),
        icon: statusIcon(status),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
