import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bug_constants.dart';
import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';
import '../widgets/counter_tile.dart';
import 'bug_form_screen.dart';
import 'bug_list_screen.dart';
import 'report_screen.dart';

// Écran 1 : tableau de bord avec les compteurs par statut.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // Ouvre la liste avec un filtre de statut déjà choisi.
  void _openList(BuildContext context, String status) {
    final p = context.read<BugProvider>();
    p.resetFilters();
    p.setStatusFilter(status);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BugListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch : l'écran se reconstruit à chaque notifyListeners()
    final p = context.watch<BugProvider>();

    // Les 4 tuiles affichées par le GridView.builder.
    final tiles = [
      CounterTile(
        label: 'Total',
        count: p.totalCount,
        color: AppColors.ink,
        icon: Icons.list_alt,
        onTap: () => _openList(context, filterAll),
      ),
      CounterTile(
        label: 'Ouverts',
        count: p.countByStatus(statusOpen),
        color: AppColors.open,
        icon: statusIcon(statusOpen),
        onTap: () => _openList(context, statusOpen),
      ),
      CounterTile(
        label: 'En cours',
        count: p.countByStatus(statusInProgress),
        color: AppColors.inProgress,
        icon: statusIcon(statusInProgress),
        onTap: () => _openList(context, statusInProgress),
      ),
      CounterTile(
        label: 'Résolus',
        count: p.countByStatus(statusResolved),
        color: AppColors.resolved,
        icon: statusIcon(statusResolved),
        onTap: () => _openList(context, statusResolved),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: const Text('🐞 Coccinelle'),
        actions: [
          // Bonus : rapport de bugs
          IconButton(
            tooltip: 'Rapport de bugs',
            icon: const Icon(Icons.description),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ReportScreen()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bonjour 👋',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const Text(
              'Voici l\'état des anomalies de CampusApp.',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 12),

            // Bandeau des bugs critiques non résolus
            Card(
              color: p.criticalActiveCount > 0
                  ? AppColors.critical
                  : AppColors.resolved,
              child: ListTile(
                leading: Icon(
                  p.criticalActiveCount > 0
                      ? Icons.local_fire_department
                      : Icons.celebration,
                  color: Colors.white,
                ),
                title: Text(
                  p.criticalActiveCount > 0
                      ? '${p.criticalActiveCount} bug(s) critique(s) non résolu(s)'
                      : 'Aucun bug critique actif 🎉',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.white),
                onTap: () {
                  p.resetFilters();
                  p.setSeverityFilter(severityCritical);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BugListScreen()),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Grille de compteurs (GridView.builder)
            Expanded(
              child: GridView.builder(
                itemCount: tiles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.1,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, i) => tiles[i],
              ),
            ),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.list),
                    label: const Text('Anomalies'),
                    onPressed: () => _openList(context, filterAll),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.ladybug,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Signaler'),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BugFormScreen()),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
