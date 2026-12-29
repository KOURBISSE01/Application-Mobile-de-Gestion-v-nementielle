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
import '../../core/errors/failures.dart';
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
      return snapshot.docs.map((doc) => EventModel.fromFirestore(doc)).toList();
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
  Future<String> registerAttendance({
    required String eventId,
    required String nom,
    required String userId,
  }) async {
    final eventRef = _events.doc(eventId);
    final participantRef =
        eventRef.collection(AppStrings.participantsCollection).doc(userId);

    try {
      // Le SDK Web normalise les rejets du callback en erreurs Firebase.
      // Retourner les refus métier, puis les lever hors de cette frontière.
      final result = await _firestore.runTransaction<Object>((transaction) async {
        final eventSnapshot = await transaction.get(eventRef);
        if (!eventSnapshot.exists) return const EventNotFoundFailure();
        final event = EventModel.fromFirestore(eventSnapshot);
        if (!event.isActive) return const EventNotFoundFailure();

        final participant = await transaction.get(participantRef);
        if (participant.exists) return const DuplicateScanFailure();

        // Ces lectures et écritures sont rejouées ensemble en cas de conflit.
        transaction.set(participantRef, {
          'nom': nom,
          'event_id': eventId,
          'timestamp': FieldValue.serverTimestamp(),
        });
        transaction.update(eventRef, {
          'participant_count': FieldValue.increment(1),
        });
        return event.name;
      });
      if (result is Failure) throw result;
      return result as String;
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      // Les règles peuvent refuser le commit concurrent avant que le SDK
      // rejoue la transaction. Relire le serveur, sans réessayer l'écriture.
      final currentEvent =
          await eventRef.get(const GetOptions(source: Source.server));
      if (!currentEvent.exists ||
          !EventModel.fromFirestore(currentEvent).isActive) {
        throw const EventNotFoundFailure();
      }
      final participant =
          await participantRef.get(const GetOptions(source: Source.server));
      if (participant.exists) throw const DuplicateScanFailure();
      rethrow;
    }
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
