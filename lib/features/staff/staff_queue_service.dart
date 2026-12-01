import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';

import 'staff_mock.dart';
import 'staff_models.dart';

class StaffQueueService extends ChangeNotifier {
  StaffTicket current;
  List<StaffTicket> queue;
  int nextNumber = 29;
  bool isPaused = false;
  bool isOpen = true;
  bool offline = false;
  int pendingActions = 0;
  int elapsedSeconds = 696;
  int extendedMinutes = 0;
  Timer? _timer;

  StaffQueueService()
      : current = StaffMock.initialCurrent(),
        queue = StaffMock.initialQueue() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      elapsedSeconds++;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get currentNumber => current.number;

  List<String> get nextNumbers =>
      queue.take(3).map((ticket) => ticket.number).toList();

  int get waitingCount => queue.length;

  int get avgWait => 26;

  int get lastEst => queue.isEmpty ? 0 : queue.last.estMinutes;

  String get nextTicketNumber => 'A-$nextNumber';

  String get elapsedLabel {
    final minutes = (elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _count() {
    if (offline) {
      pendingActions++;
    }
  }

  String callNext() {
    final index = queue.indexWhere(
      (ticket) =>
          ticket.status != TicketStatus.urgent &&
          ticket.status != TicketStatus.absent &&
          ticket.status != TicketStatus.alertExpired,
    );

    if (index == -1) {
      _count();
      notifyListeners();
      return 'File vide';
    }

    return callDirect(queue[index].number);
  }

  String callDirect(String number) {
    final index = queue.indexWhere((ticket) => ticket.number == number);
    if (index == -1) {
      _count();
      notifyListeners();
      return 'Ticket $number introuvable';
    }

    _count();
    final selected = queue.removeAt(index);
    selected.status = TicketStatus.inRoom;
    current = selected;
    elapsedSeconds = 0;
    extendedMinutes = 0;

    for (final ticket in queue) {
      if (ticket.status != TicketStatus.urgent) {
        ticket.estMinutes = math.max(2, ticket.estMinutes - 6);
      }
    }

    notifyListeners();
    return 'Appel de $number';
  }

  String markAbsent(String number) {
    final index = queue.indexWhere((ticket) => ticket.number == number);
    if (index == -1) return 'Ticket $number introuvable';

    _count();
    final ticket = queue[index];
    if (ticket.status == TicketStatus.absent) {
      ticket.status = TicketStatus.waiting;
    } else {
      ticket.status = TicketStatus.absent;
    }

    notifyListeners();
    return '$number marqué absent';
  }

  String togglePriority(String number) {
    final index = queue.indexWhere((ticket) => ticket.number == number);
    if (index == -1) return 'Ticket $number introuvable';

    _count();
    final ticket = queue[index];
    ticket.isPriority = !ticket.isPriority;

    if (ticket.isPriority) {
      queue.removeAt(index);
      int lastPriorityIndex = -1;
      for (int i = 0; i < queue.length; i++) {
        if (queue[i].status == TicketStatus.urgent || queue[i].isPriority) {
          lastPriorityIndex = i;
        }
      }
      final insertIndex = lastPriorityIndex + 1;
      queue.insert(insertIndex, ticket);
    }

    notifyListeners();
    return 'Priorité : $number';
  }

  String swapWithNext(String number) {
    final index = queue.indexWhere((ticket) => ticket.number == number);
    if (index == -1 || index >= queue.length - 1) {
      _count();
      notifyListeners();
      return 'Impossible d\'intervertir $number';
    }

    _count();
    final currentTicket = queue[index];
    final nextTicket = queue[index + 1];
    queue[index] = nextTicket;
    queue[index + 1] = currentTicket;

    notifyListeners();
    return '$number et ${nextTicket.number} inversés';
  }

  String addWalkIn({
    required String name,
    required String reason,
    bool urgent = false,
    String? urgentReason,
  }) {
    _count();
    final ticketNumber = 'A-$nextNumber';
    final now = DateTime.now();
    final arrivalStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final resolvedReason =
        (urgent && urgentReason != null && urgentReason.trim().isNotEmpty)
            ? urgentReason.trim()
            : reason;

    final newTicket = StaffTicket(
      number: ticketNumber,
      name: name,
      reason: resolvedReason,
      status: urgent ? TicketStatus.urgent : TicketStatus.noSmartphone,
      arrival: arrivalStr,
      isPriority: urgent,
      estMinutes: urgent ? 0 : lastEst + 1,
      source: 'Guichet physique',
    );

    if (urgent) {
      queue.insert(0, newTicket);
    } else {
      queue.add(newTicket);
    }

    nextNumber++;
    notifyListeners();
    return 'Ticket $ticketNumber imprimé';
  }

  String recall() {
    _count();
    notifyListeners();
    return 'Rappel micro : ${current.number}';
  }

  String extend(int m) {
    _count();
    extendedMinutes += m;
    notifyListeners();
    return 'Consultation prolongée de $m min';
  }

  String togglePause() {
    _count();
    isPaused = !isPaused;
    notifyListeners();
    return isPaused ? 'File en pause' : 'File reprise';
  }

  String closeQueue() {
    _count();
    isOpen = false;
    notifyListeners();
    return 'File fermée';
  }

  String setOffline(bool v) {
    offline = v;
    if (!offline) {
      pendingActions = 0;
      notifyListeners();
      return 'Synchronisé';
    }
    notifyListeners();
    return 'Mode hors-ligne';
  }
}