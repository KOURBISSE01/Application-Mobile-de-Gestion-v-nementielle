// ============================================================
// domain/entities/participant_entity.dart — Entité Participant
// ============================================================

class ParticipantEntity {
  final String id;
  final String nom;
  final String eventId;
  final DateTime timestamp;

  const ParticipantEntity({
    required this.id,
    required this.nom,
    required this.eventId,
    required this.timestamp,
  });
}
