import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/bug_constants.dart';
import '../models/bug.dart';
import '../providers/bug_provider.dart';
import '../widgets/app_style.dart';

// Écran 4 : formulaire de signalement.
// - sans paramètre  : création d'un nouveau bug
// - avec "bug"      : modification d'un bug existant
class BugFormScreen extends StatefulWidget {
  final Bug? bug;

  const BugFormScreen({super.key, this.bug});

  @override
  State<BugFormScreen> createState() => _BugFormScreenState();
}

class _BugFormScreenState extends State<BugFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final stepsCtrl = TextEditingController();

  // Valeurs des listes déroulantes (toujours une valeur choisie)
  String module = appModules.first; // "Connexion"
  String severity = severityMedium;

  bool get isEdit => widget.bug != null;

  @override
  void initState() {
    super.initState();
    // En modification : on pré-remplit les champs.
    final bug = widget.bug;
    if (bug != null) {
      titleCtrl.text = bug.title;
      descriptionCtrl.text = bug.description;
      stepsCtrl.text = bug.steps;
      module = bug.module;
      severity = bug.severity;
    }
  }

  @override
  void dispose() {
    for (final c in [titleCtrl, descriptionCtrl, stepsCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  // Validator commun : champ obligatoire.
  String? _required(String? value, String message) {
    if (value == null || value.trim().isEmpty) {
      return message;
    }
    return null;
  }

  void _save() {
    // 1. Exécuter les validators : si un champ est invalide, on s'arrête.
    if (!formKey.currentState!.validate()) return;

    final p = context.read<BugProvider>();
    String message;

    // 2. Créer ou modifier via le provider.
    if (isEdit) {
      final old = widget.bug!;
      p.updateBug(Bug(
        id: old.id,
        title: titleCtrl.text.trim(),
        description: descriptionCtrl.text.trim(),
        module: module,
        severity: severity,
        status: old.status, // le statut ne change que dans l'écran Traitement
        steps: stepsCtrl.text.trim(),
        createdAt: old.createdAt,
      ));
      message = '✏️ ${old.id} modifié';
    } else {
      final bug = p.addBug(
        title: titleCtrl.text,
        description: descriptionCtrl.text,
        module: module,
        severity: severity,
        steps: stepsCtrl.text,
      );
      message = '🐞 ${bug.id} signalé, merci !';
    }

    // 3. Message de confirmation puis retour à l'écran précédent.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ladybug,
        foregroundColor: Colors.white,
        title: Text(isEdit ? 'Modifier le bug' : 'Signaler un bug'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Titre *',
                hintText: 'Ex : Crash au clic sur "Se connecter"',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) =>
                  _required(value, 'Le titre est obligatoire'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: descriptionCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),

            // Module
            const Text('Module', style: TextStyle(color: AppColors.grey)),
            DropdownButton<String>(
              value: module,
              isExpanded: true,
              items: appModules
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => module = v);
              },
            ),
            const SizedBox(height: 12),

            // Gravité (avec la couleur et l'icône)
            const Text('Gravité', style: TextStyle(color: AppColors.grey)),
            DropdownButton<String>(
              value: severity,
              isExpanded: true,
              items: severities
                  .map((s) => DropdownMenuItem(
                        value: s,
                        child: Row(
                          children: [
                            Icon(severityIcon(s), color: severityColor(s)),
                            const SizedBox(width: 8),
                            Text(s),
                          ],
                        ),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => severity = v);
              },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: stepsCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Étapes de reproduction *',
                hintText: '1. Ouvrir l\'application\n2. ...\n3. Le bug apparaît',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) => _required(
                  value, 'Les étapes de reproduction sont obligatoires'),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ladybug,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(14),
              ),
              icon: const Icon(Icons.save),
              label: Text(isEdit ? 'Enregistrer les modifications' : 'Signaler le bug'),
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
