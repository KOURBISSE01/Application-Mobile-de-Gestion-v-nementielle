import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:club_attendance/core/errors/failures.dart';
import 'package:club_attendance/data/repositories/event_repository_impl.dart';
import 'package:club_attendance/domain/usecases/register_attendance_usecase.dart';

// Reproduit le refus de commit concurrent observé sur l'émulateur, que le
// faux Firestore ne simule pas (il n'exécute pas les règles).
class ConflictFirestore extends FakeFirebaseFirestore {
  bool denyNextCommit = false;
  @override
  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler,
      {Duration timeout = const Duration(seconds: 30),
      int maxAttempts = 5}) async {
    if (denyNextCommit) {
      denyNextCommit = false;
      throw FirebaseException(
          plugin: 'cloud_firestore', code: 'permission-denied');
    }
    return super.runTransaction(transactionHandler,
        timeout: timeout, maxAttempts: maxAttempts);
  }
}

void main() {
  late ConflictFirestore firestore;
  late EventRepositoryImpl repository;
  late RegisterAttendanceUseCase scan;
  late String atelierA;

  setUp(() async {
    firestore = ConflictFirestore();
    repository = EventRepositoryImpl(firestore: firestore);
    scan = RegisterAttendanceUseCase(repository);
    atelierA =
        await repository.createEvent(name: 'Atelier A', location: 'Salle A');
  });

  Future<String> point(String uid, String name, {String? event}) => scan(
        qrData: 'club_attendance:${event ?? atelierA}',
        nom: name,
        userId: uid,
      );

  test('deux sessions conservent leurs noms, leur heure et un compteur de deux',
      () async {
    expect(await point('alpha', 'Alpha'), 'Atelier A');
    expect(await point('beta', 'Bêta'), 'Atelier A');
    final reloaded = EventRepositoryImpl(firestore: firestore);
    final event = await reloaded.getEventById(atelierA);
    final participants = await reloaded.getParticipantsStream(atelierA).first;
    expect(event!.participantCount, 2);
    expect(participants.map((p) => p.nom), unorderedEquals(['Alpha', 'Bêta']));
    expect(participants.map((p) => p.id), unorderedEquals(['alpha', 'beta']));
    expect(participants.every((p) => p.eventId == atelierA), isTrue);
    final raw =
        await firestore.doc('events/$atelierA/participants/alpha').get();
    expect(raw.data()!['timestamp'], isA<Timestamp>());
  });

  test(
      'un doublon conserve le nom et l’heure du premier pointage et le compteur',
      () async {
    await point('alpha', 'Alpha');
    await point('beta', 'Bêta');
    final path = firestore.doc('events/$atelierA/participants/alpha');
    final first = (await path.get()).data();
    await expectLater(
        point('alpha', 'Autre nom'), throwsA(isA<DuplicateScanFailure>()));
    expect((await path.get()).data(), first);
    expect((await repository.getEventById(atelierA))!.participantCount, 2);
  });

  test('le dépôt refuse aussi un doublon sans passer par le cas d’usage',
      () async {
    await point('alpha', 'Alpha');
    await expectLater(
      repository.registerAttendance(
          eventId: atelierA, nom: 'Alpha', userId: 'alpha'),
      throwsA(isA<DuplicateScanFailure>()),
    );
    expect((await repository.getEventById(atelierA))!.participantCount, 1);
  });

  test('un commit refusé après un pointage concurrent affiche le doublon',
      () async {
    await point('alpha', 'Alpha');
    final first =
        (await firestore.doc('events/$atelierA/participants/alpha').get())
            .data();
    firestore.denyNextCommit = true;
    await expectLater(
        point('alpha', 'Autre nom'), throwsA(isA<DuplicateScanFailure>()));
    expect(
        (await firestore.doc('events/$atelierA/participants/alpha').get())
            .data(),
        first);
    expect((await repository.getEventById(atelierA))!.participantCount, 1);
  });

  test('un commit refusé après clôture affiche événement fermé', () async {
    await repository.closeEvent(atelierA);
    firestore.denyNextCommit = true;
    await expectLater(
        point('alpha', 'Alpha'), throwsA(isA<EventNotFoundFailure>()));
    expect((await repository.getEventById(atelierA))!.participantCount, 0);
  });

  test('un refus sans doublon ni clôture conserve son erreur Firebase',
      () async {
    firestore.denyNextCommit = true;
    await expectLater(
        point('alpha', 'Alpha'),
        throwsA(isA<FirebaseException>()
            .having((e) => e.code, 'code', 'permission-denied')));
    expect((await repository.getEventById(atelierA))!.participantCount, 0);
  });

  test('la même session peut pointer pour deux événements différents',
      () async {
    final atelierB = await repository.createEvent(name: 'Atelier B');
    await point('alpha', 'Alpha');
    expect(await point('alpha', 'Alpha', event: atelierB), 'Atelier B');
    expect((await repository.getEventById(atelierA))!.participantCount, 1);
    expect((await repository.getEventById(atelierB))!.participantCount, 1);
  });

  test('un événement clôturé ne reçoit ni présence ni incrément', () async {
    await repository.closeEvent(atelierA);
    await expectLater(
        point('alpha', 'Alpha'), throwsA(isA<EventNotFoundFailure>()));
    expect((await repository.getEventById(atelierA))!.participantCount, 0);
    expect(
        (await firestore.collection('events/$atelierA/participants').get())
            .docs,
        isEmpty);
  });

  test('un événement absent ne crée aucun document', () async {
    await expectLater(point('alpha', 'Alpha', event: 'absent'),
        throwsA(isA<EventNotFoundFailure>()));
    expect((await firestore.doc('events/absent').get()).exists, isFalse);
    expect(
        (await firestore.collection('events/absent/participants').get()).docs,
        isEmpty);
  });

  for (final qr in [
    'https://example.com',
    'club_attendance:',
    'club_attendance:a/b',
    'club_attendance:.',
    'club_attendance:..'
  ]) {
    test('QR invalide refusé puis QR valide accepté : $qr', () async {
      await expectLater(scan(qrData: qr, nom: 'Alpha', userId: 'alpha'),
          throwsA(isA<InvalidQrFailure>()));
      expect((await repository.getEventById(atelierA))!.participantCount, 0);
      expect(await point('alpha', 'Alpha'), 'Atelier A');
      expect((await repository.getEventById(atelierA))!.participantCount, 1);
    });
  }

  test('les espaces normalisés du QR n’altèrent pas le nom de confirmation',
      () async {
    final result = await scan(
        qrData: 'club_attendance: $atelierA ', nom: 'Alpha', userId: 'alpha');
    expect(result, 'Atelier A');
    expect((await repository.getEventById(atelierA))!.participantCount, 1);
  });
}
