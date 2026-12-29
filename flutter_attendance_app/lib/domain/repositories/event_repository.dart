// ============================================================
// domain/repositories/event_repository.dart
// Interface abstraite — le contrat que la couche data doit respecter
// ============================================================

import '../entities/event_entity.dart';
import '../entities/participant_entity.dart';

abstract class EventRepository {
  /// Crée un nouvel événement et retourne son ID
  Future<String> createEvent({
    required String name,
    String? location,
  });

  /// Récupère la liste des événements en temps réel (Stream)
  Stream<List<EventEntity>> getEventsStream();

  /// Récupère un événement par son ID
  Future<EventEntity?> getEventById(String eventId);

  /// Récupère les participants d'un événement en temps réel
  Stream<List<ParticipantEntity>> getParticipantsStream(String eventId);

  /// Enregistre atomiquement la présence et retourne le nom de l'événement.
  /// Refuse un événement fermé ou une session déjà enregistrée.
  Future<String> registerAttendance({
    required String eventId,
    required String nom,
    required String userId,
  });

  /// Ferme un événement (is_active = false)
  Future<void> closeEvent(String eventId);

  /// Supprime un événement et ses participants
  Future<void> deleteEvent(String eventId);
}
