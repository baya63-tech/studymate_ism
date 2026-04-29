// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/subject_tile.dart';
import 'add_revision_screen.dart';
import 'subject_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper();

  List<String> _matieres = [];
  Map<String, int> _totaux = {};
  Map<String, int> _revises = {};
  Map<String, int> _progression = {'total': 0, 'revises': 0};
  String _nomEtudiant = 'Étudiant';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() => _isLoading = true);

    // Préférences
    final prefs = await SharedPreferences.getInstance();
    final nom = prefs.getString(keyNomEtudiant) ?? 'Étudiant';

    // Base de données
    final matieres = await _db.getMatieres();
    final progression = await _db.getProgressionGlobale();

    final Map<String, int> totaux = {};
    final Map<String, int> revises = {};
    for (final m in matieres) {
      totaux[m] = await _db.countByMatiere(m);
      revises[m] = await _db.countRevisesByMatiere(m);
    }

    if (mounted) {
      setState(() {
        _nomEtudiant = nom;
        _matieres = matieres;
        _totaux = totaux;
        _revises = revises;
        _progression = progression;
        _isLoading = false;
      });
    }
  }

  double get _progressionGlobale {
    final total = _progression['total'] ?? 0;
    if (total == 0) return 0;
    return (_progression['revises'] ?? 0) / total;
  }

  void _ouvrirAjout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddRevisionScreen()),
    );
    _chargerDonnees();
  }

  void _ouvrirDetail(String matiere) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectDetailScreen(matiere: matiere),
      ),
    );
    _chargerDonnees();
  }

  void _ouvrirParametres() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
    _chargerDonnees();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(appName),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Paramètres',
            onPressed: _ouvrirParametres,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _chargerDonnees,
              child: CustomScrollView(
                slivers: [
                  // ─── En-tête de bienvenue ───────────────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primaryContainer,
                            colorScheme.secondaryContainer,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bonjour, $_nomEtudiant 👋',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ISM Sfax – Suivi des révisions',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 16),
                          // Progression globale
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Progression globale',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: _progressionGlobale,
                                        minHeight: 8,
                                        backgroundColor:
                                            colorScheme.surface.withValues(alpha:0.5),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${(_progressionGlobale * 100).toStringAsFixed(0)} %',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_progression['revises']} / ${_progression['total']} révisions terminées',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ─── Titre liste matières ───────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 4),
                      child: Text(
                        'Mes matières',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                  // ─── Liste des matières ─────────────────────────────────
                  _matieres.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.school_outlined,
                                    size: 64,
                                    color: colorScheme.onSurfaceVariant
                                        .withValues(alpha:0.4)),
                                const SizedBox(height: 12),
                                Text(
                                  'Aucune révision pour l\'instant',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          color: colorScheme.onSurfaceVariant),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Appuyez sur + pour ajouter une révision',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final m = _matieres[index];
                              return SubjectTile(
                                matiere: m,
                                total: _totaux[m] ?? 0,
                                revises: _revises[m] ?? 0,
                                onTap: () => _ouvrirDetail(m),
                              );
                            },
                            childCount: _matieres.length,
                          ),
                        ),

                  const SliverToBoxAdapter(
                      child: SizedBox(height: 80)), // espace FAB
                ],
              ),
            ),

      // ─── FAB ─────────────────────────────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _ouvrirAjout,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
}
