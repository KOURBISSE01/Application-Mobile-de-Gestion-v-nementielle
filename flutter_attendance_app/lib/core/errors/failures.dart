// ============================================================
// core/errors/failures.dart — Gestion des erreurs (Clean Arch)
// ============================================================

/// Classe abstraite de base pour toutes les erreurs métier
abstract class Failure {
  final String message;
  const Failure(this.message);
}

/// Erreur Firebase / réseau
class FirebaseFailure extends Failure {
  const FirebaseFailure(super.message);
}

/// Erreur d'authentification
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Participant déjà enregistré
class DuplicateScanFailure extends Failure {
  const DuplicateScanFailure()
      : super('Vous êtes déjà enregistré pour cet événement');
}

/// Événement introuvable ou inactif
class EventNotFoundFailure extends Failure {
  const EventNotFoundFailure() : super('Événement introuvable ou fermé');
}

/// QR Code invalide
class InvalidQrFailure extends Failure {
  const InvalidQrFailure() : super('QR Code invalide');
}

/// Erreur de validation des données
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
