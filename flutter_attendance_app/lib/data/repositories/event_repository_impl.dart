// ============================================================
// data/repositories/event_repository_impl.dart
// Implémentation Firebase de EventRepository
// ============================================================

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/participant_entity.dart';
import '../../domain/repositories/event_repository.dart';
import '../../core/constants/app_strings.dart';
import '../models/event_model.dart';
import '../models/participant_model.dart';

class EventRepositoryImpl implements EventRepository {
  final FirebaseFirestore _firestore;
  final Uuid _uuid;

  EventRepositoryImpl({
    FirebaseFirestore? firestore,
    Uuid? uuid,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _uuid = uuid ?? const Uuid();

  /// Référence à la collection events
  CollectionReference get _events =>
      _firestore.collection(AppStrings.eventsCollection);

  // ──────────────────────────────────────────
  // CRÉATION D'ÉVÉNEMENT
  // ──────────────────────────────────────────
  @override
  Future<String> createEvent({
    required String name,
    String? location,
  }) async {
    final eventId = _uuid.v4(); // ID unique automatique
    final event = EventModel(
      id: eventId,
      name: name,
      location: location,
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _events.doc(eventId).set(event.toFirestore());
    return eventId;
  }

  // ──────────────────────────────────────────
  // STREAM DES ÉVÉNEMENTS (temps réel)
  // ──────────────────────────────────────────
  @override
  Stream<List<EventEntity>> getEventsStream() {
    return _events
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => EventModel.fromFirestore(doc))
          .toList();
    });
  }

  // ──────────────────────────────────────────
  // RÉCUPÉRER UN ÉVÉNEMENT PAR ID
  // ──────────────────────────────────────────
  @override
  Future<EventEntity?> getEventById(String eventId) async {
    final doc = await _events.doc(eventId).get();
    if (!doc.exists) return null;
    return EventModel.fromFirestore(doc);
  }

  // ──────────────────────────────────────────
  // STREAM DES PARTICIPANTS (temps réel)
  // ──────────────────────────────────────────
  @override
  Stream<List<ParticipantEntity>> getParticipantsStream(String eventId) {
    return _events
        .doc(eventId)
        .collection(AppStrings.participantsCollection)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ParticipantModel.fromFirestore(doc, eventId))
          .toList();
    });
  }

  // ──────────────────────────────────────────
  // ENREGISTREMENT DE PRÉSENCE
  // ──────────────────────────────────────────
  @override
  Future<void> registerAttendance({
    required String eventId,
    required String nom,
    required String userId,
  }) async {
    final batch = _firestore.batch();

    // Ajouter le participant dans la sous-collection
    final participantRef = _events
        .doc(eventId)
        .collection(AppStrings.participantsCollection)
        .doc(userId);

    batch.set(participantRef, {
      'nom': nom,
      'event_id': eventId,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Incrémenter le compteur de participants
    final eventRef = _events.doc(eventId);
    batch.update(eventRef, {
      'participant_count': FieldValue.increment(1),
    });

    await batch.commit();
  }

  // ──────────────────────────────────────────
  // VÉRIFIER DOUBLE SCAN
  // ──────────────────────────────────────────
  @override
  Future<bool> isAlreadyRegistered({
    required String eventId,
    required String userId,
  }) async {
    final doc = await _events
        .doc(eventId)
        .collection(AppStrings.participantsCollection)
        .doc(userId)
        .get();
    return doc.exists;
  }

  // ──────────────────────────────────────────
  // FERMER UN ÉVÉNEMENT
  // ──────────────────────────────────────────
  @override
  Future<void> closeEvent(String eventId) async {
    await _events.doc(eventId).update({'is_active': false});
  }

  // ──────────────────────────────────────────
  // SUPPRIMER UN ÉVÉNEMENT
  // ──────────────────────────────────────────
  @override
  Future<void> deleteEvent(String eventId) async {
    // Supprimer tous les participants d'abord
    final participants = await _events
        .doc(eventId)
        .collection(AppStrings.participantsCollection)
        .get();

    final batch = _firestore.batch();
    for (final doc in participants.docs) {
      batch.delete(doc.reference);
    }
    // Supprimer l'événement lui-même
    batch.delete(_events.doc(eventId));
    await batch.commit();
  }
}
