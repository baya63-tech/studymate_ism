// lib/screens/add_revision_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/revision.dart';
import '../utils/constants.dart';

class AddRevisionScreen extends StatefulWidget {
  const AddRevisionScreen({super.key});

  @override
  State<AddRevisionScreen> createState() => _AddRevisionScreenState();
}

class _AddRevisionScreenState extends State<AddRevisionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseHelper();

  // Contrôleurs
  final _sujetController = TextEditingController();
  final _matiereController = TextEditingController();

  String? _matiereSelectionnee;
  String _priorite = 'Moyenne';
  DateTime _dateSelectionnee = DateTime.now();
  bool _matierePersonnalisee = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _sujetController.dispose();
    _matiereController.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('fr', 'FR'),
    );
    if (date != null) {
      setState(() => _dateSelectionnee = date);
    }
  }

  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final matiere = _matierePersonnalisee ? _matiereController.text.trim() : (_matiereSelectionnee ?? '');

    if (matiere.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir une matière')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final revision = Revision(
      matiere: matiere,
      sujet: _sujetController.text.trim(),
      dateRevision: DateFormat('yyyy-MM-dd').format(_dateSelectionnee),
      priorite: _priorite,
    );

    await _db.insertRevision(revision);

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Révision ajoutée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle révision'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Matière', style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)), const SizedBox(height: 8),

              // Switch matière prédéfinie / personnalisée
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Liste'),
                      selected: !_matierePersonnalisee,
                      onSelected: (_) =>
                          setState(() => _matierePersonnalisee = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Personnalisée'),
                      selected: _matierePersonnalisee,
                      onSelected: (_) =>
                          setState(() => _matierePersonnalisee = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (!_matierePersonnalisee)
                DropdownButtonFormField<String>(
                  initialValue: _matiereSelectionnee,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.subject),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    hintText: 'Choisir une matière',
                  ),
                  items: matieresDefaut.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setState(() => _matiereSelectionnee = v),
                  validator: (v) => v == null ? 'Veuillez choisir une matière' : null,
                )
              else
                TextFormField(
                  controller: _matiereController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.edit_outlined),
                    labelText: 'Nom de la matière',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Ce champ est obligatoire'
                      : null,
                ),

              const SizedBox(height: 20),

              // ─── Sujet ─────────────────────────────────────────────────
              Text('Sujet à réviser',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _sujetController,
                maxLines: 2,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.notes),
                  hintText: 'Ex: Chapitre 3 – Algorithmes de tri',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Veuillez saisir un sujet'
                    : null,
              ),

              const SizedBox(height: 20),

              // ─── Date ──────────────────────────────────────────────────
              Text('Date de révision',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              InkWell(
                onTap: _choisirDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: colorScheme.outline),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_month,
                          color: colorScheme.primary),
                      const SizedBox(width: 10),
                      Text(
                        DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                            .format(_dateSelectionnee),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      Icon(Icons.edit_calendar_outlined,
                          color: colorScheme.onSurfaceVariant, size: 18),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ─── Priorité ──────────────────────────────────────────────
              Text('Priorité',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: priorites.map((p) {
                  Color couleur;
                  IconData icone;
                  switch (p) {
                    case 'Haute':
                      couleur = Colors.red.shade400;
                      icone = Icons.keyboard_double_arrow_up;
                      break;
                    case 'Moyenne':
                      couleur = Colors.orange.shade400;
                      icone = Icons.drag_handle;
                      break;
                    default:
                      couleur = Colors.green.shade400;
                      icone = Icons.keyboard_double_arrow_down;
                  }
                  final selected = _priorite == p;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () => setState(() => _priorite = p),
                        borderRadius: BorderRadius.circular(10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? couleur.withValues(alpha:0.15)
                                : colorScheme.surface,
                            border: Border.all(
                              color: selected ? couleur : colorScheme.outline,
                              width: selected ? 2 : 1,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            children: [
                              Icon(icone,
                                  color: selected
                                      ? couleur
                                      : colorScheme.onSurfaceVariant,
                                  size: 22),
                              const SizedBox(height: 4),
                              Text(
                                p,
                                style: TextStyle(
                                  color: selected
                                      ? couleur
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 32),

              // ─── Bouton Enregistrer ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _enregistrer,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label:
                      Text(_isSaving ? 'Enregistrement...' : 'Enregistrer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
