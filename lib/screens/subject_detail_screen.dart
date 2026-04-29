// lib/screens/subject_detail_screen.dart

import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/revision.dart';
import '../widgets/revision_card.dart';

class SubjectDetailScreen extends StatefulWidget {
  final String matiere;

  const SubjectDetailScreen({super.key, required this.matiere});

  @override
  State<SubjectDetailScreen> createState() => _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends State<SubjectDetailScreen> {
  final _db = DatabaseHelper();
  List<Revision> _revisions = [];
  bool _isLoading = true;

  // Filtre actif : 'Toutes', 'À faire', 'Terminées'
  String _filtre = 'Toutes';

  @override
  void initState() {
    super.initState();
    _chargerRevisions();
  }

  Future<void> _chargerRevisions() async {
    setState(() => _isLoading = true);
    final revisions = await _db.getRevisionsByMatiere(widget.matiere);
    if (mounted) {
      setState(() {
        _revisions = revisions;
        _isLoading = false;
      });
    }
  }

  List<Revision> get _revisionsFiltrees {
    switch (_filtre) {
      case 'À faire':
        return _revisions.where((r) => !r.estRevise).toList();
      case 'Terminées':
        return _revisions.where((r) => r.estRevise).toList();
      default:
        return _revisions;
    }
  }

  int get _total => _revisions.length;
  int get _terminees => _revisions.where((r) => r.estRevise).length;
  double get _progression => _total == 0 ? 0 : _terminees / _total;

  Future<void> _toggleRevise(Revision revision) async {
    await _db.toggleRevise(revision.id!, !revision.estRevise);
    await _chargerRevisions();
  }

  Future<void> _supprimerRevision(Revision revision) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
            'Supprimer la révision "${revision.sujet}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && revision.id != null) {
      await _db.deleteRevision(revision.id!);
      await _chargerRevisions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Révision supprimée')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.matiere),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ─── Carte de progression ─────────────────────────────
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Progression',
                                  style: Theme.of(context).textTheme.labelMedium),
                              Text(
                                '$_terminees / $_total terminées',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          // Indicateur circulaire
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 56,
                                height: 56,
                                child: CircularProgressIndicator(
                                  value: _progression,
                                  strokeWidth: 5,
                                  backgroundColor:
                                      colorScheme.surface.withValues(alpha:0.4),
                                ),
                              ),
                              Text(
                                '${(_progression * 100).toStringAsFixed(0)}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _progression,
                          minHeight: 6,
                          backgroundColor:
                              colorScheme.surface.withValues(alpha:0.4),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _progression == 1.0
                                ? Colors.green
                                : colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Filtres ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: ['Toutes', 'À faire', 'Terminées'].map((f) {
                      final selected = _filtre == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(f),
                          selected: selected,
                          onSelected: (_) => setState(() => _filtre = f),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 8),

                // ─── Liste des révisions ──────────────────────────────
                Expanded(
                  child: _revisionsFiltrees.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_outline,
                                  size: 56,
                                  color: colorScheme.onSurfaceVariant
                                      .withValues(alpha:0.4)),
                              const SizedBox(height: 10),
                              Text(
                                _filtre == 'Terminées'
                                    ? 'Aucune révision terminée'
                                    : _filtre == 'À faire'
                                        ? 'Toutes les révisions sont terminées !'
                                        : 'Aucune révision pour cette matière',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: colorScheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _revisionsFiltrees.length,
                          itemBuilder: (ctx, i) {
                            final rev = _revisionsFiltrees[i];
                            return RevisionCard(
                              revision: rev,
                              onCheckboxChanged: (_) => _toggleRevise(rev),
                              onDelete: () => _supprimerRevision(rev),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
