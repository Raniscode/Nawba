import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/database/db_offline_queue_table.dart';
import '../../../../core/models/return_result.dart';
import '../../../../core/services/local_notification_service.dart';
import '../models/staff_models.dart';

abstract class StaffQueueRepo {
  Future<List<QueuePatient>> fetchQueue(String clinicId);

  Future<ReturnResult> executeQueueAction({
    required String actionType,
    required Map<String, dynamic> payload,
    required bool isOffline,
  });

  Future<ReturnResult> flushOfflineQueue();

  Future<int> getPendingSyncCount();
}

class StaffQueueRepoImpl implements StaffQueueRepo {
  final DBOfflineQueueTable _offlineTable = DBOfflineQueueTable.instance;

  @override
  Future<List<QueuePatient>> fetchQueue(String clinicId) async {
    try {
      final response = await Supabase.instance.client
          .from('tickets')
          .select()
          .eq('clinic_id', clinicId)
          .neq('status', 'completed')
          .neq('status', 'absent')
          .neq('status', 'cancelled')
          .order('is_priority', ascending: false)
          .order('created_at', ascending: true);

      final rows = (response as List<dynamic>)
          .map(
            (e) => QueuePatient.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();

      if (rows.isEmpty) {
        return StaffMock.initialQueue(clinicId);
      }
      return rows;
    } catch (_) {
      return StaffMock.initialQueue(clinicId);
    }
  }

  @override
  Future<ReturnResult> executeQueueAction({
    required String actionType,
    required Map<String, dynamic> payload,
    required bool isOffline,
  }) async {
    if (isOffline) {
      await _offlineTable.enqueueAction(
        actionType: actionType,
        payload: payload,
      );
      return const ReturnResult(
        state: true,
        message: 'Action enregistrée hors-ligne (en attente de synchro)',
      );
    }

    try {
      await _applyMutationToSupabase(actionType, payload);
      return const ReturnResult(
        state: true,
        message: 'File synchronisée avec le serveur',
      );
    } catch (_) {
      // Auto-fallback to offline queue if network drops mid-request
      await _offlineTable.enqueueAction(
        actionType: actionType,
        payload: payload,
      );
      return const ReturnResult(
        state: true,
        message: 'Réseau instable : action mise en file hors-ligne',
      );
    }
  }

  @override
  Future<ReturnResult> flushOfflineQueue() async {
    final pending = await _offlineTable.getPendingActions();
    if (pending.isEmpty) {
      return const ReturnResult(
        state: true,
        message: 'Aucune action hors-ligne en attente',
      );
    }

    int syncedCount = 0;
    for (final row in pending) {
      final id = row['id'].toString();
      final actionType = row['action_type'].toString();
      final payload =
          jsonDecode(row['payload_json'].toString()) as Map<String, dynamic>;

      try {
        await _applyMutationToSupabase(actionType, payload);
        await _offlineTable.markSynced(id);
        syncedCount++;
      } catch (e) {
        return ReturnResult(
          state: false,
          message:
              'Échec de synchronisation ($syncedCount/${pending.length} synchronisées)',
        );
      }
    }

    return ReturnResult(
      state: true,
      message: '$syncedCount actions hors-ligne synchronisées',
    );
  }

  @override
  Future<int> getPendingSyncCount() {
    return _offlineTable.getPendingCount();
  }

  Future<void> _applyMutationToSupabase(
    String actionType,
    Map<String, dynamic> payload,
  ) async {
    final client = Supabase.instance.client;

    switch (actionType) {
      case 'complete_patient':
        final ticketId = payload['ticket_id'] as String;
        if (!ticketId.startsWith('seed_')) {
          await client
              .from('tickets')
              .update({'status': 'completed'})
              .eq('id', ticketId);
        }
        final nextTicketId = payload['next_ticket_id'] as String?;
        if (nextTicketId != null && !nextTicketId.startsWith('seed_')) {
          await client
              .from('tickets')
              .update({'status': 'arrived'})
              .eq('id', nextTicketId);
        }
        final remainingCount = payload['remaining_count'] as int? ?? 0;
        final thirdTicketNumber = payload['urgent_ticket_number'] as String?;
        if (remainingCount == 3 && thirdTicketNumber != null) {
          await LocalNotificationService.showUrgentNotification(
            title: 'Nawba - Alerte File d\'attente',
            body:
                'Plus que 3 patients avant le ticket $thirdTicketNumber. Notification envoyée.',
          );
        }
        break;

      case 'mark_absent':
        final ticketId = payload['ticket_id'] as String;
        if (!ticketId.startsWith('seed_')) {
          await client
              .from('tickets')
              .update({'status': 'absent'})
              .eq('id', ticketId);
        }
        break;

      case 'toggle_priority':
        final ticketId = payload['ticket_id'] as String;
        final isPriority = payload['is_priority'] as bool? ?? true;
        if (!ticketId.startsWith('seed_')) {
          await client
              .from('tickets')
              .update({'is_priority': isPriority})
              .eq('id', ticketId);
        }
        break;

      case 'add_walk_in':
        final ticketJson = Map<String, dynamic>.from(
          payload['ticket'] as Map<String, dynamic>,
        );
        await client.from('tickets').upsert(ticketJson);
        break;
    }
  }
}
