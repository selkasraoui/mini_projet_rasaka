import 'package:flutter/material.dart';

import '../models/bug.dart';
import 'app_style.dart';
import 'pill.dart';

// Carte d'un bug dans la liste : barre de couleur à gauche = gravité.
class BugCard extends StatelessWidget {
  final Bug bug;
  final VoidCallback onTap;

  const BugCard({super.key, required this.bug, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = severityColor(bug.severity);
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias, // coupe la barre de couleur aux coins arrondis
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 6)),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(severityIcon(bug.severity), color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bug.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${bug.id} • ${bug.module}',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Pill.severity(bug.severity),
                        Pill.status(bug.status),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
