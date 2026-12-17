import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';
import '../widgets/empty_message.dart';
import '../widgets/pill.dart';
import '../widgets/section_card.dart';
import 'bug_form_screen.dart';
import 'status_screen.dart';

// Écran 3 : détail d'un bug (description, étapes, historique, modifier, supprimer).
class BugDetailScreen extends StatelessWidget {
  final String bugId; // on garde l'id, et on relit le bug dans le provider

  const BugDetailScreen({super.key, required this.bugId});

  // Suppression AVEC confirmation (boîte de dialogue).
  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer ce bug ?'),
        content: Text('Le signalement $bugId et son historique seront '
            'définitivement supprimés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: AppColors.critical),
            ),
          ),
        ],
      ),
    );

    // Après un "await", l'écran a pu disparaître : on vérifie.
    if (confirmed != true || !context.mounted) return;

    context.read<BugProvider>().deleteBug(bugId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('🗑️ $bugId supprimé')),
    );
    Navigator.pop(context); // retour à la liste
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BugProvider>();
    final bug = p.findById(bugId);

    // Cas où le bug n'existe plus (supprimé).
    if (bug == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail')),
        body: const EmptyMessage(
          emoji: '🫥',
          title: 'Bug introuvable',
          subtitle: 'Ce signalement a été supprimé.',
        ),
      );
    }

    final history = p.historyFor(bugId);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: Text(bug.id),
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BugFormScreen(bug: bug)),
            ),
          ),
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            bug.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [Pill.severity(bug.severity), Pill.status(bug.status)],
          ),
          const SizedBox(height: 8),
          Text(
            'Module : ${bug.module}  •  Signalé le ${formatDate(bug.createdAt)}',
            style: const TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 12),

          // Action principale, placée en haut (jamais cachée par une SnackBar)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.ladybug,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
            icon: const Icon(Icons.build),
            label: const Text('Traiter ce bug'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StatusScreen(bugId: bugId)),
            ),
          ),
          const SizedBox(height: 16),

          SectionCard(
            title: 'Description',
            icon: Icons.notes,
            child: Text(
              bug.description.isEmpty ? 'Aucune description.' : bug.description,
            ),
          ),
          SectionCard(
            title: 'Étapes de reproduction',
            icon: Icons.format_list_numbered,
            child: Text(bug.steps),
          ),
          SectionCard(
            title: 'Historique (${history.length})',
            icon: Icons.history,
            child: history.isEmpty
                ? const Text('Pas encore d\'historique.')
                : Column(
                    // Une ligne par changement de statut
                    children: history
                        .map((h) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: statusColor(h.status),
                                child: Icon(statusIcon(h.status),
                                    color: Colors.white, size: 20),
                              ),
                              title: Text('Statut : ${h.status}'),
                              subtitle: Text(
                                  '${formatDate(h.date)}\n« ${h.comment} »'),
                              isThreeLine: true,
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
