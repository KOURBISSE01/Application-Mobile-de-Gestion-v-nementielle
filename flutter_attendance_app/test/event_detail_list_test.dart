import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:club_attendance/data/repositories/event_repository_impl.dart';
import 'package:club_attendance/domain/entities/event_entity.dart';
import 'package:club_attendance/presentation/providers/providers.dart';
import 'package:club_attendance/presentation/screens/admin/event_detail_screen.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late EventRepositoryImpl repository;
  late String eventId;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    repository = EventRepositoryImpl(firestore: firestore);
    eventId = await repository.createEvent(
      name: 'CJM-23 — Suivi en direct',
      location: 'Salle 105',
    );
  });

  Future<void> open(WidgetTester tester) async {
    final EventEntity event = (await repository.getEventById(eventId))!;
    final container = ProviderContainer(
      overrides: [eventRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: EventDetailScreen(event: event)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('la liste et le compteur se mettent à jour en direct',
      (tester) async {
    await open(tester);
    expect(find.text('En attente de participants...'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await repository.registerAttendance(
        eventId: eventId, nom: 'Membre Alpha', userId: 'alpha');
    await tester.pumpAndSettle();
    expect(find.text('Membre Alpha'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await repository.registerAttendance(
        eventId: eventId, nom: 'Membre Bêta', userId: 'beta');
    await tester.pumpAndSettle();
    expect(find.text('Membre Alpha'), findsOneWidget);
    expect(find.text('Membre Bêta'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
  });

  testWidgets('la recherche filtre par nom complet, début de nom et nom absent',
      (tester) async {
    await repository.registerAttendance(
        eventId: eventId, nom: 'Membre Alpha', userId: 'alpha');
    await repository.registerAttendance(
        eventId: eventId, nom: 'Membre Bêta', userId: 'beta');
    await open(tester);

    final searchField = find.byKey(const ValueKey('participants-search-field'));
    Finder inList(String name) =>
        find.descendant(of: find.byType(ListView), matching: find.text(name));
    expect(searchField, findsOneWidget);
    expect(inList('Membre Alpha'), findsOneWidget);
    expect(inList('Membre Bêta'), findsOneWidget);

    await tester.enterText(searchField, 'Membre Alpha');
    await tester.pumpAndSettle();
    expect(inList('Membre Alpha'), findsOneWidget);
    expect(inList('Membre Bêta'), findsNothing);
    expect(find.text('2'), findsOneWidget);

    await tester.enterText(searchField, 'Membre Al');
    await tester.pumpAndSettle();
    expect(inList('Membre Alpha'), findsOneWidget);
    expect(inList('Membre Bêta'), findsNothing);

    await tester.enterText(searchField, 'membre bê');
    await tester.pumpAndSettle();
    expect(inList('Membre Alpha'), findsNothing);
    expect(inList('Membre Bêta'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);

    await tester.enterText(searchField, 'Inconnu');
    await tester.pumpAndSettle();
    expect(find.text('Membre Alpha'), findsNothing);
    expect(inList('Membre Alpha'), findsNothing);
    expect(inList('Membre Bêta'), findsNothing);
    expect(find.text('Aucun participant trouvé'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('Effacer la recherche'));
    await tester.pumpAndSettle();
    expect(inList('Membre Alpha'), findsOneWidget);
    expect(inList('Membre Bêta'), findsOneWidget);
    expect(find.text('Aucun participant trouvé'), findsNothing);
  });
}
