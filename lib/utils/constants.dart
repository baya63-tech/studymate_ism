// lib/utils/constants.dart

const String appName = 'StudyMate ISM';

// Noms de la base de données
const String dbName = 'studymate.db';
const int dbVersion = 1;

// Table révisions
const String tableRevisions = 'revisions';
const String colId = 'id';
const String colMatiere = 'matiere';
const String colSujet = 'sujet';
const String colDateRevision = 'date_revision';
const String colPriorite = 'priorite';
const String colEstRevise = 'est_revise';
const String colDateCreation = 'date_creation';

// Priorités
const List<String> priorites = ['Haute', 'Moyenne', 'Basse'];

// Matières par défaut
const List<String> matieresDefaut = [
  'Mathématiques',
  'Informatique',
  'Anglais',
  'Français',
  'Physique',
  'Gestion',
  'Marketing',
  'Comptabilité',
  'Droit',
  'Autre',
];

// Clés SharedPreferences
const String keyNomEtudiant = 'nom_etudiant';
const String keyThemeSombre = 'theme_sombre';
