import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bug_constants.dart';
import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';
import '../widgets/bug_card.dart';
import '../widgets/empty_message.dart';
import 'bug_detail_screen.dart';
import 'bug_form_screen.dart';

// Écran 2 : liste des anomalies avec recherche et filtres (gravité, statut).
class BugListScreen extends StatefulWidget {
  const BugListScreen({super.key});

  @override
  State<BugListScreen> createState() => _BugListScreenState();
}

class _BugListScreenState extends State<BugListScreen> {
  final searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // On reprend la recherche déjà mémorisée dans le provider.
    searchCtrl.text = context.read<BugProvider>().search;
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  // Construit une liste déroulante de filtre (même code pour gravité et statut).
  Widget _filterDropdown({
    required String label,
    required String value,
    required List<String> values,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButton<String>(
      value: value,
      isExpanded: true,
      items: [filterAll, ...values]
          .map((v) => DropdownMenuItem(
                value: v,
                child: Text(v == filterAll ? '$label : tous' : v),
              ))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  void _resetAll(BugProvider p) {
    searchCtrl.clear();
    p.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BugProvider>();
    final list = p.filteredBugs;

    // Les 3 cas d'affichage : aucun bug du tout, aucun résultat, liste.
    Widget content;
    if (p.bugs.isEmpty) {
      content = const EmptyMessage(
        emoji: '🐞',
        title: 'Aucune coccinelle ici !',
        subtitle: 'Tout fonctionne… pour l\'instant.\n'
            'Signalez le premier bug avec le bouton +.',
      );
    } else if (list.isEmpty) {
      content = EmptyMessage(
        emoji: '🔍',
        title: 'Aucun bug ne correspond',
        subtitle: 'Essayez une autre recherche ou effacez les filtres.',
        buttonLabel: 'Effacer les filtres',
        onPressed: () => _resetAll(p),
      );
    } else {
      content = ListView.builder(
        padding: const EdgeInsets.only(bottom: 80), // place pour le bouton +
        itemCount: list.length,
        itemBuilder: (_, i) => BugCard(
          bug: list[i],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BugDetailScreen(bugId: list[i].id),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: const Text('Anomalies'),
        actions: [
          IconButton(
            tooltip: 'Effacer les filtres',
            icon: const Icon(Icons.filter_alt_off),
            onPressed: () => _resetAll(p),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        tooltip: 'Signaler un bug',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BugFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Recherche
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: searchCtrl,
              decoration: const InputDecoration(
                labelText: 'Rechercher (titre, module, n°)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: p.setSearch,
            ),
          ),
          // Filtres
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _filterDropdown(
                    label: 'Gravité',
                    value: p.severityFilter,
                    values: severities,
                    onChanged: p.setSeverityFilter,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _filterDropdown(
                    label: 'Statut',
                    value: p.statusFilter,
                    values: statuses,
                    onChanged: p.setStatusFilter,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${list.length} anomalie(s) affichée(s) sur ${p.totalCount}',
                style: const TextStyle(color: AppColors.grey),
              ),
            ),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}
