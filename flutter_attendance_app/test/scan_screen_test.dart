import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mobile_scanner/src/mobile_scanner_view_attributes.dart';
import 'package:mobile_scanner/src/objects/start_options.dart';
import 'package:club_attendance/data/repositories/event_repository_impl.dart';
import 'package:club_attendance/presentation/providers/providers.dart';
import 'package:club_attendance/presentation/screens/user/scan_screen.dart';

// Seule la caméra physique est remplacée ; l'écran, le cas d'usage et le dépôt
// réels sont exécutés. Ces tests ne constituent pas une recette sur téléphone.
class TestCamera extends MobileScannerPlatform {
  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Widget buildCameraView() => const ColoredBox(color: Colors.black);
  @override
  Future<MobileScannerViewAttributes> start(StartOptions options) async =>
      const MobileScannerViewAttributes(
          currentTorchMode: TorchState.off, size: Size(640, 480));
  @override
  Future<void> stop() async {}
  @override
  Future<void> updateScanWindow(Rect? window) async {}
  @override
  Future<void> dispose() async {}
}

class DelayedRepository extends EventRepositoryImpl {
  DelayedRepository({required super.firestore});
  Completer<void>? pending;
  @override
  Future<String> registerAttendance(
      {required String eventId,
      required String nom,
      required String userId}) async {
    await pending?.future;
    return super.registerAttendance(eventId: eventId, nom: nom, userId: userId);
  }
}

void main() {
  late FakeFirebaseFirestore firestore;
  late DelayedRepository repository;
  late ProviderContainer container;
  late String event;
  late MobileScannerPlatform originalCamera;

  setUp(() async {
    originalCamera = MobileScannerPlatform.instance;
    MobileScannerPlatform.instance = TestCamera();
    firestore = FakeFirebaseFirestore();
    repository = DelayedRepository(firestore: firestore);
    event = await repository.createEvent(name: 'Atelier A');
    container = ProviderContainer(
        overrides: [eventRepositoryProvider.overrideWithValue(repository)]);
    container
        .read(userSessionProvider.notifier)
        .setUserSession('alpha', 'Alpha');
  });
  tearDown(() {
    container.dispose();
    MobileScannerPlatform.instance = originalCamera;
  });

  Future<void> open(WidgetTester tester) async {
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      // animate_do programme des Future.delayed(Duration.zero), même sur
      // la dernière frame. Les vider après démontage évite leur fuite.
      await tester.pump();
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ScanScreen()),
    ));
    await tester.pumpAndSettle();
  }

  Future<void> detect(WidgetTester tester, String qr) async {
    tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!(
      BarcodeCapture(barcodes: [Barcode(rawValue: qr)]),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Future<void> scanAgain(WidgetTester tester) async {
    await tester.tap(find.text('Scanner un autre QR Code'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'le nom confirmé vient du pointage et un second scan affiche un refus',
      (tester) async {
    await open(tester);
    expect(find.text('Alpha'), findsOneWidget);
    await detect(tester, 'club_attendance: $event ');
    expect(find.text('Présence enregistrée pour\n"Atelier A"'), findsOneWidget);
    final first =
        (await firestore.doc('events/$event/participants/alpha').get()).data();
    await scanAgain(tester);
    await detect(tester, 'club_attendance:$event');
    expect(find.text('Vous êtes déjà enregistré pour cet événement'),
        findsOneWidget);
    expect((await repository.getEventById(event))!.participantCount, 1);
    expect(
        (await firestore.doc('events/$event/participants/alpha').get()).data(),
        first);
  });

  testWidgets('un QR invalide ou fermé ne bloque pas la lecture suivante',
      (tester) async {
    final closed = await repository.createEvent(name: 'Atelier B');
    await repository.closeEvent(closed);
    await open(tester);
    await detect(tester, 'sans-rapport');
    expect(find.text('QR Code invalide'), findsOneWidget);
    await scanAgain(tester);
    await detect(tester, 'club_attendance:$closed');
    expect(find.text('Événement introuvable ou fermé'), findsOneWidget);
    await scanAgain(tester);
    await detect(tester, 'club_attendance:$event');
    expect(find.text('Présence enregistrée pour\n"Atelier A"'), findsOneWidget);
    expect((await repository.getEventById(closed))!.participantCount, 0);
    expect((await repository.getEventById(event))!.participantCount, 1);
  });

  testWidgets('une réponse tardive d’Alpha ne devient pas le résultat de Bêta',
      (tester) async {
    repository.pending = Completer<void>();
    await open(tester);
    final detector =
        tester.widget<MobileScanner>(find.byType(MobileScanner)).onDetect!;
    detector(BarcodeCapture(
        barcodes: [Barcode(rawValue: 'club_attendance:$event')]));
    await tester.pump();
    container.read(userSessionProvider.notifier).clearSession();
    container.read(userSessionProvider.notifier).setUserSession('beta', 'Bêta');
    repository.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Bêta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Présence enregistrée pour\n"Atelier A"'), findsNothing);
    await detect(tester, 'club_attendance:$event');
    expect(find.text('Présence enregistrée pour\n"Atelier A"'), findsOneWidget);
    final beta =
        (await firestore.doc('events/$event/participants/beta').get()).data();
    expect(beta!['nom'], 'Bêta');
    expect((await repository.getEventById(event))!.participantCount, 2);
  });
}
