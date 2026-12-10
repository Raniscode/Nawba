import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../core/models/return_result.dart';
import '../../../core/services/local_notification_service.dart';
import '../../history/data/models/visit_record.dart';
import '../../history/data/repositories/history_repo.dart';
import '../data/models/active_ticket.dart';
import '../data/repositories/ticket_repo.dart';
import 'ticket_state.dart';

class TicketCubit extends Cubit<TicketState> {
  final TicketRepo _repo = GetIt.I<TicketRepo>();
  final HistoryRepo _historyRepo = GetIt.I<HistoryRepo>();
  Timer? _timer;

  TicketCubit() : super(const TicketState());

  Future<void> loadActiveTicket() async {
    emit(state.copyWith(isLoading: true));
    try {
      final loaded = await _repo.loadActiveTicket();
      emit(
        state.copyWith(
          ticket: loaded,
          clearTicket: loaded == null,
          isLoading: false,
          urgentMode: loaded?.urgentMode ?? false,
          arrivalConfirmed: loaded?.arrivalConfirmed ?? false,
        ),
      );
      if (loaded != null && loaded.urgentMode && !loaded.arrivalConfirmed) {
        _startUrgentCountdown();
      }
    } catch (_) {
      emit(state.copyWith(isLoading: false));
    }
  }

  Future<ReturnResult> takeTicket({
    required String clinicId,
    required String clinicName,
    required String specialty,
  }) async {
    _timer?.cancel();
    emit(state.copyWith(isLoading: true, clearToast: true));

    final result = await _repo.createTicket(
      clinicId: clinicId,
      clinicName: clinicName,
      specialty: specialty,
    );

    final saved = await _repo.loadActiveTicket();
    emit(
      state.copyWith(
        ticket: saved,
        clearTicket: saved == null,
        isLoading: false,
        urgentMode: false,
        confirmSecondsLeft: 21,
        arrivalConfirmed: false,
        clearToast: true,
      ),
    );
    return result;
  }

  Future<ReturnResult> refresh() async {
    final current = state.ticket;
    if (current == null) {
      return const ReturnResult(state: false, message: 'Aucun ticket actif');
    }

    final nextRemaining = (current.remainingPatients - 1).clamp(0, 999);
    final updated = current.copyWith(
      nowServing: current.nowServing + 1,
      remainingPatients: nextRemaining,
      etaMinutes: (current.etaMinutes - 5).clamp(5, 999),
      updatedAgo: "à l'instant",
    );

    final result = await _repo.updateTicket(updated);
    emit(state.copyWith(ticket: updated));

    if (nextRemaining <= 3 && !state.urgentMode && !updated.arrivalConfirmed) {
      await setUrgentMode(true);
    }

    return result;
  }

  Future<void> setUrgentMode(bool on) async {
    final current = state.ticket;
    if (current == null) return;
    _timer?.cancel();

    if (on) {
      final urgentRemaining = current.remainingPatients <= 3
          ? current.remainingPatients
          : 3;
      final updated = current.copyWith(
        remainingPatients: urgentRemaining,
        urgentMode: true,
        arrivalConfirmed: false,
      );

      await _repo.updateTicket(updated);
      emit(
        state.copyWith(
          ticket: updated,
          urgentMode: true,
          confirmSecondsLeft: 21,
          arrivalConfirmed: false,
        ),
      );

      await _triggerUrgentNotification(updated);
      _startUrgentCountdown();
    } else {
      final updated = current.copyWith(
        remainingPatients: current.remainingPatients <= 3
            ? 6
            : current.remainingPatients,
        urgentMode: false,
      );
      await _repo.updateTicket(updated);
      emit(
        state.copyWith(
          ticket: updated,
          urgentMode: false,
          confirmSecondsLeft: 21,
        ),
      );
    }
  }

  void _startUrgentCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final nextSeconds = state.confirmSecondsLeft - 1;
      if (nextSeconds <= 0) {
        onCountdownEnd();
      } else {
        emit(state.copyWith(confirmSecondsLeft: nextSeconds));
      }
    });
  }

  Future<void> _triggerUrgentNotification(ActiveTicket ticket) async {
    try {
      await LocalNotificationService.showUrgentNotification(
        title: 'Nawba — Votre tour approche !',
        body:
            'Plus que ${ticket.remainingPatients} patients avant ${ticket.number} (${ticket.clinicName}). Confirmez votre arrivée.',
      );
    } catch (_) {
      // Safe fallback on emulators or platforms where local notifications fail.
    }
  }

  Future<ReturnResult> confirmArrival() async {
    final current = state.ticket;
    if (current == null) {
      return const ReturnResult(state: false, message: 'Aucun ticket actif');
    }

    _timer?.cancel();
    final updated = current.copyWith(
      urgentMode: false,
      arrivalConfirmed: true,
      updatedAgo: "à l'instant",
    );

    await _repo.updateTicket(updated);

    final visitRecord = VisitRecord.fromConfirmedTicket(updated);
    await _historyRepo.addVisit(visitRecord);

    emit(
      state.copyWith(
        ticket: updated,
        urgentMode: false,
        arrivalConfirmed: true,
      ),
    );

    return const ReturnResult(
      state: true,
      message: 'Présence confirmée au secrétariat',
    );
  }

  Future<void> onCountdownEnd() async {
    _timer?.cancel();
    final current = state.ticket;
    if (current == null) {
      emit(state.copyWith(urgentMode: false));
      return;
    }

    final incrementedNumber = _shiftTicketNumber(current.number, 5);
    final updated = current.copyWith(
      number: incrementedNumber,
      position: current.position + 5,
      totalInQueue: current.totalInQueue + 5,
      remainingPatients: current.remainingPatients + 5,
      arrivalMinutes: current.arrivalMinutes + 10,
      urgentMode: false,
      updatedAgo: "à l'instant",
    );

    await _repo.updateTicket(updated);

    emit(
      state.copyWith(
        ticket: updated,
        urgentMode: false,
        confirmSecondsLeft: 21,
        toastMessage: 'Ticket reculé de 5 places',
        toastDetail:
            'Nouveau créneau mis à jour : $incrementedNumber estimé à ${TicketState.formatMinutes(updated.arrivalMinutes)}',
      ),
    );
  }

  String _shiftTicketNumber(String number, int delta) {
    final parts = number.split('-');
    if (parts.length == 2) {
      final parsed = int.tryParse(parts[1]);
      if (parsed != null) {
        return '${parts[0]}-${parsed + delta}';
      }
    }
    return number;
  }

  Future<ReturnResult> cedePlace() async {
    final current = state.ticket;
    if (current == null) {
      return const ReturnResult(state: false, message: 'Aucun ticket actif');
    }

    final updated = current.copyWith(
      arrivalMinutes: current.arrivalMinutes + 10,
      etaMinutes: current.etaMinutes + 10,
      updatedAgo: "à l'instant",
    );

    await _repo.updateTicket(updated);

    emit(
      state.copyWith(
        ticket: updated,
        toastMessage: 'Place cédée (+10 min)',
        toastDetail:
            'Nouvelle arrivée estimée : ${TicketState.formatMinutes(updated.arrivalMinutes)}',
      ),
    );

    return const ReturnResult(state: true, message: 'Place cédée (+10 min)');
  }

  void adjustTravel(int delta) {
    final current = state.ticket;
    if (current == null) return;

    final updated = current.copyWith(
      travelMinutes: (current.travelMinutes + delta).clamp(5, 90),
    );
    emit(state.copyWith(ticket: updated));
    unawaited(_repo.updateTicket(updated));
  }

  Future<ReturnResult> cancelTicket() async {
    final current = state.ticket;
    _timer?.cancel();
    if (current == null) {
      return const ReturnResult(state: false, message: 'Aucun ticket actif');
    }

    final result = await _repo.cancelTicket(current.id);
    emit(
      state.copyWith(
        clearTicket: true,
        urgentMode: false,
        arrivalConfirmed: false,
        confirmSecondsLeft: 21,
        clearToast: true,
      ),
    );
    return result;
  }

  void dismissToast() {
    emit(state.copyWith(clearToast: true));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
