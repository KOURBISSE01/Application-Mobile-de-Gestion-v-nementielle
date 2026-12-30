// ============================================================
// presentation/screens/admin/event_detail_screen.dart
// Détail d'un événement : QR Code, participants, actions
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/constants/app_strings.dart';
import '../../../domain/entities/event_entity.dart';
import '../../../domain/entities/participant_entity.dart';
import '../../../presentation/providers/providers.dart';
import '../../../data/datasources/excel_service.dart';

class EventDetailScreen extends ConsumerWidget {
  final EventEntity event;

  const EventDetailScreen({super.key, required this.event});

  // Format du QR Code : "club_attendance:EVENT_ID"
  String get _qrData => 'club_attendance:${event.id}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final participantsAsync = ref.watch(participantsStreamProvider(event.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          event.name,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Menu d'actions
          PopupMenuButton<String>(
            color: AppTheme.cardDark,
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) => _handleAction(context, ref, value),
            itemBuilder: (_) => [
              if (event.isActive)
                const PopupMenuItem(
                  value: 'close',
                  child: Row(
                    children: [
                      Icon(Icons.block_rounded, color: Colors.orange, size: 20),
                      SizedBox(width: 12),
                      Text('Fermer l\'événement',
                          style: TextStyle(color: AppTheme.textPrimary)),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        color: AppTheme.accentColor, size: 20),
                    SizedBox(width: 12),
                    Text(AppStrings.deleteEvent,
                        style: TextStyle(color: AppTheme.accentColor)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statut de l'événement
            _StatusBanner(isActive: event.isActive),

            const SizedBox(height: 20),

            // Section QR Code
            _QrSection(qrData: _qrData, event: event),

            const SizedBox(height: 24),

            // Participants
            participantsAsync.when(
              data: (participants) => _ParticipantsSection(
                event: event,
                participants: participants,
                onExport: () => _exportExcel(context, ref, participants),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Erreur: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAction(
      BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(eventRepositoryProvider);

    if (action == 'close') {
      final confirmed = await _showConfirmDialog(
        context,
        title: 'Fermer l\'événement ?',
        message: 'Les membres ne pourront plus scanner ce QR Code.',
        confirmText: 'Fermer',
        confirmColor: Colors.orange,
      );
      if (confirmed == true) {
        await repo.closeEvent(event.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.eventClosed2)),
          );
          Navigator.pop(context);
        }
      }
    } else if (action == 'delete') {
      final confirmed = await _showConfirmDialog(
        context,
        title: 'Supprimer l\'événement ?',
        message: 'Tous les participants seront également supprimés. Cette action est irréversible.',
        confirmText: 'Supprimer',
        confirmColor: AppTheme.accentColor,
      );
      if (confirmed == true) {
        await repo.deleteEvent(event.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.eventDeleted)),
          );
          Navigator.pop(context);
        }
      }
    }
  }

  Future<void> _exportExcel(
    BuildContext context,
    WidgetRef ref,
    List<ParticipantEntity> participants,
  ) async {
    if (participants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aucun participant à exporter.')),
      );
      return;
    }

    try {
      final excelService = ref.read(excelServiceProvider);
      final exported = await excelService.exportParticipants(
        event: event,
        participants: participants,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exported
                  ? AppStrings.exportSuccess
                  : 'Partage annulé ou indisponible. Le fichier n’a pas été exporté.',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Export Excel impossible. Vérifiez l’accès au partage ou réessayez.',
            ),
          ),
        );
      }
    }
  }

  Future<bool?> _showConfirmDialog(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmText,
    required Color confirmColor,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: const TextStyle(color: AppTheme.textPrimary)),
        content: Text(message,
            style: const TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: confirmColor),
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// WIDGET : Bannière statut
// ──────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final bool isActive;
  const _StatusBanner({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.secondaryColor.withOpacity(0.1)
            : Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive
              ? AppTheme.secondaryColor.withOpacity(0.4)
              : Colors.white24,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isActive ? Icons.circle : Icons.circle,
            size: 10,
            color: isActive ? AppTheme.secondaryColor : AppTheme.textSecondary,
          ),
          const SizedBox(width: 10),
          Text(
            isActive ? 'Événement actif — Scan autorisé' : 'Événement fermé — Scan désactivé',
            style: TextStyle(
              color: isActive ? AppTheme.secondaryColor : AppTheme.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// WIDGET : Section QR Code
// ──────────────────────────────────────────
class _QrSection extends StatelessWidget {
  final String qrData;
  final EventEntity event;

  const _QrSection({required this.qrData, required this.event});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.qr_code_2_rounded, color: AppTheme.primaryColor),
              SizedBox(width: 10),
              Text(
                'QR Code de l\'événement',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // QR Code
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 200,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF0F0F1A),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF0F0F1A),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ID de l'événement
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fingerprint_rounded,
                    size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    event.id,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppTheme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────
// WIDGET : Section participants
// ──────────────────────────────────────────
class _ParticipantsSection extends StatelessWidget {
  final EventEntity event;
  final List<ParticipantEntity> participants;
  final VoidCallback onExport;

  const _ParticipantsSection({
    required this.event,
    required this.participants,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // En-tête avec compteur et bouton export
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.people_rounded,
                    color: AppTheme.primaryColor, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Participants',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${participants.length}',
                    style: const TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            // Bouton export Excel
            if (participants.isNotEmpty)
              TextButton.icon(
                onPressed: onExport,
                icon: const Icon(Icons.download_rounded,
                    size: 16, color: AppTheme.secondaryColor),
                label: const Text(
                  'Excel',
                  style: TextStyle(color: AppTheme.secondaryColor),
                ),
              ),
          ],
        ),

        const SizedBox(height: 12),

        // Liste des participants
        if (participants.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: const Column(
              children: [
                Icon(Icons.hourglass_empty_rounded,
                    size: 40, color: AppTheme.textSecondary),
                SizedBox(height: 12),
                Text(
                  'En attente de participants...',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
                Text(
                  'Partagez le QR Code pour commencer',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 12),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: participants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final p = participants[i];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    // Avatar avec initiales
                    CircleAvatar(
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
                      radius: 20,
                      child: Text(
                        p.nom.isNotEmpty
                            ? p.nom[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.nom,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('dd/MM/yyyy — HH:mm:ss').format(p.timestamp),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Numéro de rang
                    Text(
                      '#${i + 1}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

        const SizedBox(height: 24),
      ],
    );
  }
}
