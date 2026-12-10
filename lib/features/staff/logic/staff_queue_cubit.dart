import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../core/models/return_result.dart';
import '../../../core/services/preferences_service.dart';
import '../data/data/models/staff_models.dart';
import '../data/data/repositories/staff_queue_repo.dart';
import 'staff_queue_state.dart';

class StaffQueueCubit extends Cubit<StaffQueueState> {
  final StaffQueueRepo _repo = GetIt.I<StaffQueueRepo>();
  int _walkInSequence = 28;

  StaffQueueCubit()
    : super(
        StaffQueueState(
          isOffline: PreferencesService.instance.getStaffOfflineMode(),
        ),
      ) {
    _initState();
  }

  Future<void> _initState() async {
    final pending = await _repo.getPendingSyncCount();
    emit(
      state.copyWith(
        isOffline: PreferencesService.instance.getStaffOfflineMode(),
        pendingSyncCount: pending,
      ),
    );
    await loadQueue(state.clinicId);
  }

  Future<void> loadQueue([String clinicId = 'clinic_benali']) async {
    emit(
      state.copyWith(isLoading: true, clinicId: clinicId, clearFeedback: true),
    );
    final all = await _repo.fetchQueue(clinicId);
    final pending = await _repo.getPendingSyncCount();

    QueuePatient? current;
    final waiting = <QueuePatient>[];

    if (all.isNotEmpty) {
      final arrivedIndex = all.indexWhere((p) => p.status == 'arrived');
      if (arrivedIndex != -1) {
        current = all[arrivedIndex];
        for (int i = 0; i < all.length; i++) {
          if (i != arrivedIndex) waiting.add(all[i]);
        }
      } else {
        current = all.first;
        waiting.addAll(all.skip(1));
      }
    }

    _sortWaitingList(waiting);

    emit(
      state.copyWith(
        isLoading: false,
        currentPatient: current,
        clearCurrentPatient: current == null,
        waitingList: waiting,
        pendingSyncCount: pending,
      ),
    );
  }

  void togglePause() {
    emit(state.copyWith(isPaused: !state.isPaused));
  }

  Future<ReturnResult> callNextPatient() async {
    final current = state.currentPatient;
    final waiting = List<QueuePatient>.from(state.waitingList);

    if (current == null && waiting.isEmpty) {
      const res = ReturnResult(
        state: false,
        message: 'Aucun patient dans la file d\'attente',
      );
      emit(
        state.copyWith(feedbackMessage: res.message, feedbackSuccess: false),
      );
      return res;
    }

    final nextPatient = waiting.isNotEmpty ? waiting.removeAt(0) : null;
    final updatedWaiting = _recalculatePositions(waiting);
    final urgentTicketNumber = updatedWaiting.length == 3
        ? updatedWaiting[2].ticketNumber
        : null;

    final result = await _repo.executeQueueAction(
      actionType: 'complete_patient',
      payload: {
        'ticket_id': current?.id ?? '',
        'next_ticket_id': nextPatient?.id,
        'remaining_count': updatedWaiting.length,
        'urgent_ticket_number': urgentTicketNumber,
      },
      isOffline: state.isOffline,
    );

    final pending = await _repo.getPendingSyncCount();

    emit(
      state.copyWith(
        currentPatient: nextPatient?.copyWith(status: 'arrived', position: 1),
        clearCurrentPatient: nextPatient == null,
        waitingList: updatedWaiting,
        servedTodayCount: current != null
            ? state.servedTodayCount + 1
            : state.servedTodayCount,
        pendingSyncCount: pending,
        feedbackMessage: result.message,
        feedbackSuccess: result.state,
      ),
    );

    return result;
  }

  Future<ReturnResult> markAbsent(String ticketId) async {
    final waiting = List<QueuePatient>.from(state.waitingList);
    QueuePatient? current = state.currentPatient;
    bool clearCurrent = false;

    if (current != null && current.id == ticketId) {
      if (waiting.isNotEmpty) {
        current = waiting.removeAt(0).copyWith(status: 'arrived', position: 1);
      } else {
        current = null;
        clearCurrent = true;
      }
    } else {
      waiting.removeWhere((p) => p.id == ticketId);
    }

    final updatedWaiting = _recalculatePositions(waiting);

    final result = await _repo.executeQueueAction(
      actionType: 'mark_absent',
      payload: {'ticket_id': ticketId},
      isOffline: state.isOffline,
    );

    final pending = await _repo.getPendingSyncCount();

    emit(
      state.copyWith(
        currentPatient: current,
        clearCurrentPatient: clearCurrent,
        waitingList: updatedWaiting,
        absentCount: state.absentCount + 1,
        pendingSyncCount: pending,
        feedbackMessage: result.message,
        feedbackSuccess: result.state,
      ),
    );

    return result;
  }

  Future<ReturnResult> togglePriority(String ticketId) async {
    final waiting = List<QueuePatient>.from(state.waitingList);
    final idx = waiting.indexWhere((p) => p.id == ticketId);
    if (idx == -1) {
      return const ReturnResult(state: false, message: 'Ticket introuvable');
    }

    final target = waiting[idx];
    final newPriority = !target.isPriority;
    waiting[idx] = target.copyWith(
      isPriority: newPriority,
      status: newPriority ? 'urgent' : 'waiting',
    );

    _sortWaitingList(waiting);
    final updatedWaiting = _recalculatePositions(waiting);

    final result = await _repo.executeQueueAction(
      actionType: 'toggle_priority',
      payload: {'ticket_id': ticketId, 'is_priority': newPriority},
      isOffline: state.isOffline,
    );

    final pending = await _repo.getPendingSyncCount();

    emit(
      state.copyWith(
        waitingList: updatedWaiting,
        pendingSyncCount: pending,
        feedbackMessage: result.message,
        feedbackSuccess: result.state,
      ),
    );

    return result;
  }

  Future<ReturnResult> addWalkIn({
    required String patientName,
    required String specialty,
    bool isPriority = false,
  }) async {
    final prefix = isPriority ? 'P' : 'W';
    final ticketNumber = '$prefix-${_walkInSequence++}';
    final newPatient = QueuePatient(
      id: 'walkin_${DateTime.now().millisecondsSinceEpoch}',
      clinicId: state.clinicId,
      clinicName: 'Clinique Benali',
      specialty: specialty,
      patientName: patientName.trim(),
      ticketNumber: ticketNumber,
      status: isPriority ? 'urgent' : 'waiting',
      isPriority: isPriority,
      isWalkIn: true,
      position: state.waitingList.length + 2,
      etaMinutes: (state.waitingList.length + 1) * 10,
      createdAt: DateTime.now(),
    );

    final waiting = List<QueuePatient>.from(state.waitingList)..add(newPatient);
    _sortWaitingList(waiting);
    final updatedWaiting = _recalculatePositions(waiting);

    final result = await _repo.executeQueueAction(
      actionType: 'add_walk_in',
      payload: {'ticket': newPatient.toJson()},
      isOffline: state.isOffline,
    );

    final pending = await _repo.getPendingSyncCount();

    emit(
      state.copyWith(
        waitingList: updatedWaiting,
        walkInCount: state.walkInCount + 1,
        pendingSyncCount: pending,
        feedbackMessage: result.message,
        feedbackSuccess: result.state,
      ),
    );

    return result;
  }

  Future<ReturnResult> toggleOfflineMode(bool isOffline) async {
    await PreferencesService.instance.setStaffOfflineMode(isOffline);
    emit(state.copyWith(isOffline: isOffline, clearFeedback: true));

    if (!isOffline) {
      return syncPendingActions();
    }

    const res = ReturnResult(
      state: true,
      message: 'Mode hors-ligne activé (sauvegarde SQLite locale)',
    );
    emit(state.copyWith(feedbackMessage: res.message, feedbackSuccess: true));
    return res;
  }

  Future<ReturnResult> syncPendingActions() async {
    final result = await _repo.flushOfflineQueue();
    final pending = await _repo.getPendingSyncCount();
    emit(
      state.copyWith(
        pendingSyncCount: pending,
        feedbackMessage: result.message,
        feedbackSuccess: result.state,
      ),
    );
    if (result.state && pending == 0) {
      await loadQueue(state.clinicId);
    }
    return result;
  }

  void clearFeedback() {
    emit(state.copyWith(clearFeedback: true));
  }

  void _sortWaitingList(List<QueuePatient> list) {
    list.sort((a, b) {
      if (a.isPriority != b.isPriority) {
        return a.isPriority ? -1 : 1;
      }
      return a.createdAt.compareTo(b.createdAt);
    });
  }

  List<QueuePatient> _recalculatePositions(List<QueuePatient> list) {
    return List.generate(list.length, (index) {
      return list[index].copyWith(
        position: index + 2,
        etaMinutes: (index + 1) * 10,
      );
    });
  }
}
