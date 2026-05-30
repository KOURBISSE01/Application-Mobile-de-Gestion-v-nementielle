// ============================================================
// domain/usecases/register_attendance_usecase.dart
// Cas d'usage : Enregistrement de présence via QR Code
// ============================================================

import '../repositories/event_repository.dart';
import '../../core/errors/failures.dart';

class RegisterAttendanceUseCase {
  final EventRepository repository;

  RegisterAttendanceUseCase(this.repository);

  /// Exécute la logique d'enregistrement
  /// Lance une [Failure] si une règle métier est violée
  Future<void> call({
    required String qrData,        // Données brutes du QR Code
    required String nom,           // Nom de l'utilisateur
    required String userId,        // Identifiant unique de l'utilisateur
  }) async {
    // 1. Valider le format du QR Code
    final eventId = _parseQrCode(qrData);
    if (eventId == null) {
      throw const InvalidQrFailure();
    }

    // 2. Vérifier que l'événement existe et est actif
    final event = await repository.getEventById(eventId);
    if (event == null) {
      throw const EventNotFoundFailure();
    }
    if (!event.isActive) {
      throw const EventNotFoundFailure();
    }

    // 3. Vérifier le double scan
    final alreadyRegistered = await repository.isAlreadyRegistered(
      eventId: eventId,
      userId: userId,
    );
    if (alreadyRegistered) {
      throw const DuplicateScanFailure();
    }

    // 4. Enregistrer la présence
    await repository.registerAttendance(
      eventId: eventId,
      nom: nom,
      userId: userId,
    );
  }

  /// Parse le QR Code pour extraire l'event_id
  /// Format attendu : "club_attendance:EVENT_ID"
  String? _parseQrCode(String qrData) {
    const prefix = 'club_attendance:';
    if (qrData.startsWith(prefix)) {
      final eventId = qrData.substring(prefix.length).trim();
      return eventId.isNotEmpty ? eventId : null;
    }
    return null;
  }
}
