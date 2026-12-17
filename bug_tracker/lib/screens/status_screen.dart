import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bug_constants.dart';
import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';
import '../widgets/empty_message.dart';
import '../widgets/pill.dart';

// Écran 5 : traitement = changement de statut + commentaire.
// Le cycle est imposé : ouvert -> en cours -> résolu -> (rouvert) ouvert.
class StatusScreen extends StatefulWidget {
  final String bugId;

  const StatusScreen({super.key, required this.bugId});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final formKey = GlobalKey<FormState>();
  final commentCtrl = TextEditingController();

  @override
  void dispose() {
    commentCtrl.dispose();
    super.dispose();
  }

  // Texte du bouton selon l'action.
  String _buttonLabel(String current) {
    if (current == statusOpen) return 'Passer "en cours"';
    if (current == statusInProgress) return 'Marquer "résolu"';
    return 'Rouvrir le bug';
  }

  void _apply(String newStatus) {
    if (!formKey.currentState!.validate()) return;
    context.read<BugProvider>().changeStatus(widget.bugId, commentCtrl.text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('✅ Statut mis à jour : $newStatus')),
    );
    Navigator.pop(context); // retour au détail, où l'historique est à jour
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BugProvider>();
    final bug = p.findById(widget.bugId);

    if (bug == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Traitement')),
        body: const EmptyMessage(
          emoji: '🫥',
          title: 'Bug introuvable',
          subtitle: 'Ce signalement a été supprimé.',
        ),
      );
    }

    final next = p.nextStatus(bug.status);
    final isReopen = bug.status == statusResolved;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: Text('Traiter ${bug.id}'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              bug.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 16),

            // Statut actuel -> nouveau statut
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('Actuel',
                            style: TextStyle(color: AppColors.grey)),
                        const SizedBox(height: 6),
                        Pill.status(bug.status),
                      ],
                    ),
                    const Icon(Icons.arrow_forward, size: 32),
                    Column(
                      children: [
                        const Text('Nouveau',
                            style: TextStyle(color: AppColors.grey)),
                        const SizedBox(height: 6),
                        Pill.status(next),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Cycle : ouvert → en cours → résolu. '
              'Un bug résolu peut être rouvert si le défaut réapparaît.',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: commentCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Commentaire *',
                hintText: isReopen
                    ? 'Pourquoi le défaut réapparaît-il ?'
                    : 'Ex : correction du contrôle du mot de passe',
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Un commentaire est obligatoire pour tracer le changement';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: statusColor(next),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              icon: Icon(isReopen ? Icons.replay : statusIcon(next)),
              label: Text(_buttonLabel(bug.status)),
              onPressed: () => _apply(next),
            ),
          ],
        ),
      ),
    );
  }
}
