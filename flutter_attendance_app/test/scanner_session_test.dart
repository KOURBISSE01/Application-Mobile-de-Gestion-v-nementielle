import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:club_attendance/presentation/providers/providers.dart';

void main() {
  for (final failed in [false, true]) {
    test(
        'un nouveau membre ne voit pas le résultat ${failed ? 'd’erreur' : 'de succès'} du précédent',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final subscription = container.listen(scannerProvider, (_, __) {});
      addTearDown(subscription.close);
      container
          .read(userSessionProvider.notifier)
          .setUserSession('alpha', 'Alpha');
      container.read(scannerProvider);
      if (failed) {
        container.read(scannerProvider.notifier).setError('Déjà enregistré');
      } else {
        container.read(scannerProvider.notifier).setSuccess('Atelier A');
      }
      container.read(userSessionProvider.notifier).clearSession();
      expect(container.read(scannerProvider).scanState, ScanState.idle);
      expect(container.read(scannerProvider).message, isNull);
      container
          .read(userSessionProvider.notifier)
          .setUserSession('beta', 'Bêta');
      expect(container.read(userSessionProvider)!.uid, 'beta');
      expect(container.read(userSessionProvider)!.name, 'Bêta');
      expect(container.read(scannerProvider).scanState, ScanState.idle);
      expect(container.read(scannerProvider).message, isNull);
    });
  }
}
