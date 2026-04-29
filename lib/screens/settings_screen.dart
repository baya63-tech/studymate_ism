// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nomController = TextEditingController();
  bool _themeSombre = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerPreferences();
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  Future<void> _chargerPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nomController.text = prefs.getString(keyNomEtudiant) ?? '';
      _themeSombre = prefs.getBool(keyThemeSombre) ?? false;
      _isLoading = false;
    });
  }

  Future<void> _sauvegarderNom() async {
    final nom = _nomController.text.trim();
    if (nom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez entrer votre nom')),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyNomEtudiant, nom);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nom sauvegardé !'),
          backgroundColor: Colors.green,
        ),
      );
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _basculerTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyThemeSombre, value);
    setState(() => _themeSombre = value);
    // Notifie le widget parent via un callback si implémenté
    // Pour l'instant : redémarrage requis ou usage d'un state manager
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Thème sombre activé (redémarrez l\'app)'
                : 'Thème clair activé (redémarrez l\'app)',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ─── Section Profil ───────────────────────────────────
                _sectionHeader('Profil étudiant', Icons.person_outline),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            _nomController.text.isNotEmpty
                                ? _nomController.text[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nomController,
                          decoration: InputDecoration(
                            labelText: 'Votre prénom / nom',
                            prefixIcon: const Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onChanged: (_) => setState(() {}),
                          onFieldSubmitted: (_) => _sauvegarderNom(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _sauvegarderNom,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Sauvegarder'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ─── Section Apparence ────────────────────────────────
                _sectionHeader('Apparence', Icons.palette_outlined),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Thème sombre'),
                        subtitle: const Text(
                            'Activer le mode nuit pour ménager vos yeux'),
                        secondary: Icon(
                          _themeSombre
                              ? Icons.dark_mode
                              : Icons.light_mode_outlined,
                          color: colorScheme.primary,
                        ),
                        value: _themeSombre,
                        onChanged: _basculerTheme,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ─── Section À propos ─────────────────────────────────
                _sectionHeader('À propos', Icons.info_outline),
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(Icons.school,
                            color: colorScheme.primary),
                        title: const Text(appName),
                        subtitle:
                            const Text('Gestionnaire de révisions – ISM Sfax'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: Icon(Icons.code,
                            color: colorScheme.primary),
                        title: const Text('Version'),
                        trailing: Text(
                          '1.0.0',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: Icon(Icons.storage_outlined,
                            color: colorScheme.primary),
                        title: const Text('Stockage'),
                        subtitle: const Text('SQLite local + SharedPreferences'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _sectionHeader(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
