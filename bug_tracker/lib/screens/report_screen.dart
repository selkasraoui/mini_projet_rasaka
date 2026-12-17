import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Clipboard (inclus dans Flutter)
import 'package:provider/provider.dart';

import '../data/bug_constants.dart';
import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';

// BONUS : rapport de bugs en texte, copiable dans le presse-papiers
// (pour le coller dans un e-mail ou un document). Aucun fichier, aucun package.
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  String _buildReport(BugProvider p) {
    final lines = <String>[
      'RAPPORT DE BUGS - CampusApp',
      'Généré le ${formatDate(DateTime.now())}',
      '',
      'Total : ${p.totalCount}',
    ];
    for (final s in statuses) {
      lines.add('- $s : ${p.countByStatus(s)}');
    }
    lines.add('');
    lines.add('Par gravité :');
    for (final g in severities) {
      final n = p.bugs.where((b) => b.severity == g).length;
      lines.add('- $g : $n');
    }
    lines.add('');
    lines.add('Bugs non résolus :');
    final active = p.bugs.where((b) => b.status != statusResolved).toList();
    if (active.isEmpty) {
      lines.add('Aucun 🎉');
    }
    for (final b in active) {
      lines.add('- ${b.id} [${b.severity}] [${b.status}] ${b.module} : ${b.title}');
    }
    return lines.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final report = _buildReport(context.watch<BugProvider>());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: const Text('Rapport de bugs'),
        actions: [
          IconButton(
            tooltip: 'Copier',
            icon: const Icon(Icons.copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: report));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('📋 Rapport copié')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              report,
              style: const TextStyle(fontFamily: 'monospace', height: 1.5),
            ),
          ),
        ),
      ),
    );
  }
}
