import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/database/db_ticket_table.dart';
import '../../../../core/models/return_result.dart';
import '../../../../core/services/preferences_service.dart';
import '../models/active_ticket.dart';

abstract class TicketRepo {
  Future<ActiveTicket?> loadActiveTicket();

  Future<ReturnResult> createTicket({
    required String clinicId,
    required String clinicName,
    required String specialty,
  });

  Future<ReturnResult> updateTicket(ActiveTicket ticket);

  Future<ReturnResult> cancelTicket(String ticketId);
}

class TicketRepoImpl implements TicketRepo {
  final DBTicketTable _dbTable;

  TicketRepoImpl({DBTicketTable? dbTable})
    : _dbTable = dbTable ?? DBTicketTable();

  @override
  Future<ActiveTicket?> loadActiveTicket() async {
    return _dbTable.getActiveTicket();
  }

  @override
  Future<ReturnResult> createTicket({
    required String clinicId,
    required String clinicName,
    required String specialty,
  }) async {
    final ticket = ActiveTicket(
      id: 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      clinicId: clinicId,
      clinicName: clinicName,
      specialty: specialty,
      number: 'A-27',
      nowServing: 14,
      position: 13,
      totalInQueue: 13,
      remainingPatients: 12,
      etaMinutes: 45,
      travelMinutes: 20,
      arrivalMinutes: 700,
      updatedAgo: "à l'instant",
      urgentMode: false,
      arrivalConfirmed: false,
    );

    await _dbTable.saveActiveTicket(ticket);

    try {
      final phone = PreferencesService.instance.getUserPhone();
      final fcmToken = PreferencesService.instance.getFcmToken();
      await Supabase.instance.client
          .from('tickets')
          .upsert(ticket.toJson(patientPhone: phone, fcmToken: fcmToken));
    } catch (_) {
      // Offline-first: local SQLite persistence already succeeded.
    }

    return ReturnResult(
      state: true,
      message: 'Ticket ${ticket.number} réservé',
    );
  }

  @override
  Future<ReturnResult> updateTicket(ActiveTicket ticket) async {
    await _dbTable.saveActiveTicket(ticket);

    try {
      await Supabase.instance.client
          .from('tickets')
          .update({
            'status': ticket.supabaseStatus,
            'position': ticket.position,
            'eta_minutes': ticket.etaMinutes,
            'ticket_number': ticket.number,
          })
          .eq('id', ticket.id);
    } catch (_) {
      // Offline-first fallback.
    }

    return const ReturnResult(state: true, message: 'Ticket mis à jour');
  }

  @override
  Future<ReturnResult> cancelTicket(String ticketId) async {
    await _dbTable.clearActiveTicket();

    try {
      await Supabase.instance.client
          .from('tickets')
          .update({'status': 'cancelled'})
          .eq('id', ticketId);
    } catch (_) {
      // Offline-first fallback.
    }

    return const ReturnResult(state: true, message: 'Ticket annulé');
  }
}
