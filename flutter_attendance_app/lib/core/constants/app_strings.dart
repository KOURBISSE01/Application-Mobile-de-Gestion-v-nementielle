// ============================================================
// core/constants/app_strings.dart — Constantes textuelles
// ============================================================

class AppStrings {
  // App
  static const String appName = 'Club Attendance';
  static const String appTagline = 'Gestion intelligente des présences';

  // Auth
  static const String login = 'Connexion';
  static const String loginAdmin = 'Connexion Admin';
  static const String loginUser = 'Espace Membre';
  static const String email = 'Email';
  static const String password = 'Mot de passe';
  static const String yourName = 'Votre prénom et nom';
  static const String enterName = 'Entrez votre nom complet';
  static const String continueBtn = 'Continuer';
  static const String logout = 'Déconnexion';

  // Admin
  static const String dashboard = 'Tableau de bord';
  static const String events = 'Événements';
  static const String createEvent = 'Créer un événement';
  static const String eventName = 'Nom de l\'événement';
  static const String eventDate = 'Date';
  static const String eventLocation = 'Lieu (optionnel)';
  static const String participants = 'Participants';
  static const String exportExcel = 'Exporter Excel';
  static const String deleteEvent = 'Supprimer';
  static const String closeEvent = 'Fermer l\'événement';
  static const String qrCode = 'QR Code';
  static const String viewQr = 'Voir QR Code';
  static const String noEvents = 'Aucun événement pour le moment';
  static const String createFirst = 'Créez votre premier événement !';
  static const String activeEvents = 'Événements actifs';
  static const String closedEvents = 'Événements fermés';
  static const String totalParticipants = 'Total participants';

  // User / Scanner
  static const String scanQr = 'Scanner le QR Code';
  static const String scanInstructions = 'Pointez votre caméra vers le QR Code de l\'événement';
  static const String scanSuccess = 'Présence enregistrée !';
  static const String scanError = 'QR Code invalide';
  static const String alreadyScanned = 'Vous avez déjà été enregistré pour cet événement';
  static const String eventNotFound = 'Événement introuvable';
  static const String eventClosed = 'Cet événement est fermé';
  static const String welcomeUser = 'Bienvenue';

  // Errors
  static const String errorGeneric = 'Une erreur est survenue';
  static const String errorNetwork = 'Erreur de connexion réseau';
  static const String errorInvalidEmail = 'Email invalide';
  static const String errorWrongPassword = 'Mot de passe incorrect';
  static const String errorEmptyName = 'Le nom ne peut pas être vide';
  static const String errorEmptyEventName = 'Le nom de l\'événement est requis';

  // Success
  static const String eventCreated = 'Événement créé avec succès';
  static const String eventDeleted = 'Événement supprimé';
  static const String eventClosed2 = 'Événement fermé';
  static const String exportSuccess = 'Fichier Excel exporté';

  // Firestore collections
  static const String eventsCollection = 'events';
  static const String participantsCollection = 'participants';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';
}
