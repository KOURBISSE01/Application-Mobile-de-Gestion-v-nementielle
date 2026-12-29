// ============================================================
// presentation/providers/providers.dart
// Tous les providers Riverpod de l'application
// ============================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/excel_service.dart';
import '../../data/repositories/event_repository_impl.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/participant_entity.dart';
import '../../domain/repositories/event_repository.dart';
import '../../domain/usecases/register_attendance_usecase.dart';

// ──────────────────────────────────────────
// REPOSITORIES & SERVICES
// ──────────────────────────────────────────

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return EventRepositoryImpl();
});

final excelServiceProvider = Provider<ExcelService>((ref) {
  return ExcelService();
});

// ──────────────────────────────────────────
// USE CASES
// ──────────────────────────────────────────

final registerAttendanceUseCaseProvider =
    Provider<RegisterAttendanceUseCase>((ref) {
  return RegisterAttendanceUseCase(ref.read(eventRepositoryProvider));
});

// ──────────────────────────────────────────
// STREAMS (données temps réel)
// ──────────────────────────────────────────

/// Stream de tous les événements
final eventsStreamProvider = StreamProvider<List<EventEntity>>((ref) {
  return ref.read(eventRepositoryProvider).getEventsStream();
});

/// Stream des participants d'un événement spécifique
final participantsStreamProvider =
    StreamProvider.family<List<ParticipantEntity>, String>((ref, eventId) {
  return ref.read(eventRepositoryProvider).getParticipantsStream(eventId);
});

// ──────────────────────────────────────────
// AUTH STATE
// ──────────────────────────────────────────

/// Notifier pour gérer l'état de l'utilisateur connecté
class UserSessionNotifier extends StateNotifier<UserSession?> {
  UserSessionNotifier() : super(null);

  void setAdminSession(String uid, String email) {
    state = UserSession(uid: uid, email: email, isAdmin: true);
  }

  void setUserSession(String uid, String name) {
    state = UserSession(uid: uid, name: name, isAdmin: false);
  }

  void clearSession() {
    state = null;
  }
}

class UserSession {
  final String uid;
  final String? email;
  final String? name;
  final bool isAdmin;

  const UserSession({
    required this.uid,
    this.email,
    this.name,
    required this.isAdmin,
  });
}

final userSessionProvider =
    StateNotifierProvider<UserSessionNotifier, UserSession?>((ref) {
  return UserSessionNotifier();
});

// ──────────────────────────────────────────
// SCANNER STATE
// ──────────────────────────────────────────

enum ScanState { idle, scanning, success, error, duplicate, closed }

class ScannerNotifier extends StateNotifier<ScannerStateData> {
  ScannerNotifier() : super(const ScannerStateData());

  void setScanning() {
    state = const ScannerStateData(scanState: ScanState.scanning);
  }

  void setSuccess(String eventName) {
    state = ScannerStateData(
      scanState: ScanState.success,
      message: 'Présence enregistrée pour\n"$eventName"',
    );
  }

  void setError(String message) {
    state = ScannerStateData(
      scanState: ScanState.error,
      message: message,
    );
  }

  void reset() {
    state = const ScannerStateData();
  }
}

class ScannerStateData {
  final ScanState scanState;
  final String? message;

  const ScannerStateData({
    this.scanState = ScanState.idle,
    this.message,
  });
}

final scannerProvider =
    StateNotifierProvider<ScannerNotifier, ScannerStateData>((ref) {
  // Un résultat de pointage ne doit pas survivre au changement de membre.
  ref.watch(userSessionProvider);
  return ScannerNotifier();
});
