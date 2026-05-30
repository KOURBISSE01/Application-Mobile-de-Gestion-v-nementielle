// ============================================================
// domain/entities/event_entity.dart — Entité Événement
// (Pure Dart — aucune dépendance Firebase)
// ============================================================

class EventEntity {
  final String id;
  final String name;
  final String? location;
  final DateTime createdAt;
  final bool isActive;
  final int participantCount;

  const EventEntity({
    required this.id,
    required this.name,
    this.location,
    required this.createdAt,
    required this.isActive,
    this.participantCount = 0,
  });

  EventEntity copyWith({
    String? id,
    String? name,
    String? location,
    DateTime? createdAt,
    bool? isActive,
    int? participantCount,
  }) {
    return EventEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      participantCount: participantCount ?? this.participantCount,
    );
  }
}
