// ============================================================
// data/models/event_model.dart — Modèle Firestore pour Événement
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/event_entity.dart';

class EventModel extends EventEntity {
  const EventModel({
    required super.id,
    required super.name,
    super.location,
    required super.createdAt,
    required super.isActive,
    super.participantCount,
  });

  /// Crée un EventModel depuis un DocumentSnapshot Firestore
  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'],
      createdAt: (data['created_at'] as Timestamp).toDate(),
      isActive: data['is_active'] ?? true,
      participantCount: data['participant_count'] ?? 0,
    );
  }

  /// Convertit en Map pour écriture Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'location': location,
      'created_at': Timestamp.fromDate(createdAt),
      'is_active': isActive,
      'participant_count': participantCount,
    };
  }
}
