// ============================================================
// data/models/participant_model.dart — Modèle Firestore Participant
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/participant_entity.dart';

class ParticipantModel extends ParticipantEntity {
  const ParticipantModel({
    required super.id,
    required super.nom,
    required super.eventId,
    required super.timestamp,
  });

  factory ParticipantModel.fromFirestore(DocumentSnapshot doc, String eventId) {
    final data = doc.data() as Map<String, dynamic>;
    return ParticipantModel(
      id: doc.id,
      nom: data['nom'] ?? '',
      eventId: eventId,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nom': nom,
      'event_id': eventId,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }
}
