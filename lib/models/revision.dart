// lib/models/revision.dart

import '../utils/constants.dart';

class Revision {
  int? id;
  String matiere;
  String sujet;
  String dateRevision;   // format 'yyyy-MM-dd'
  String priorite;       // 'Haute' | 'Moyenne' | 'Basse'
  bool estRevise;
  String dateCreation;   // format ISO 8601

  Revision({
    this.id,
    required this.matiere,
    required this.sujet,
    required this.dateRevision,
    required this.priorite,
    this.estRevise = false,
    String? dateCreation,
  }) : dateCreation = dateCreation ?? DateTime.now().toIso8601String();

  // Convertit un objet Revision en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colMatiere: matiere,
      colSujet: sujet,
      colDateRevision: dateRevision,
      colPriorite: priorite,
      colEstRevise: estRevise ? 1 : 0,
      colDateCreation: dateCreation,
    };
  }

  // Crée un objet Revision à partir d'un Map SQLite
  factory Revision.fromMap(Map<String, dynamic> map) {
    return Revision(
      id: map[colId] as int?,
      matiere: map[colMatiere] as String,
      sujet: map[colSujet] as String,
      dateRevision: map[colDateRevision] as String,
      priorite: map[colPriorite] as String,
      estRevise: (map[colEstRevise] as int) == 1,
      dateCreation: map[colDateCreation] as String,
    );
  }

  // Copie avec modifications
  Revision copyWith({
    int? id,
    String? matiere,
    String? sujet,
    String? dateRevision,
    String? priorite,
    bool? estRevise,
    String? dateCreation,
  }) {
    return Revision(
      id: id ?? this.id,
      matiere: matiere ?? this.matiere,
      sujet: sujet ?? this.sujet,
      dateRevision: dateRevision ?? this.dateRevision,
      priorite: priorite ?? this.priorite,
      estRevise: estRevise ?? this.estRevise,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }

  @override
  String toString() {
    return 'Revision(id: $id, matiere: $matiere, sujet: $sujet, '
        'priorite: $priorite, estRevise: $estRevise)';
  }
}
