import 'dart:async';
import 'package:flutter/foundation.dart';

import 'ticket_models.dart';

class TicketService extends ChangeNotifier {
  ActiveTicket? ticket;
  bool urgentMode = false;
  int confirmSecondsLeft = 21;
  bool arrivalConfirmed = false;
  String? toastMessage;
  String? toastDetail;
  Timer? _timer;

  TicketService() {
    ticket = ActiveTicket(
      clinicName: 'Cabinet Dr Benali',
      specialty: 'Pédiatrie et Néonatalogie',
      number: 'A-23',
      nowServing: 16,
      position: 7,
      totalInQueue: 12,
      remainingPatients: 6,
      etaMinutes: 35,
      travelMinutes: 20,
      arrivalMinutes: 695,
      updatedAgo: 'il y a 2 min',
    );
  }

  String _fmt(int m) {
    final normalized = ((m % 1440) + 1440) % 1440;
    final hours = (normalized ~/ 60).toString().padLeft(2, '0');
    final minutes = (normalized % 60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  String get leaveAt {
    if (ticket == null) return '--:--';
    return _fmt(ticket!.arrivalMinutes - ticket!.travelMinutes);
  }

  void takeTicket({
    required String clinicName,
    required String specialty,
  }) {
    _timer?.cancel();
    urgentMode = false;
    arrivalConfirmed = false;
    toastMessage = null;
    toastDetail = null;
    ticket = ActiveTicket(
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
    );
    notifyListeners();
  }

  void refresh() {
    if (ticket == null) return;
    ticket!.nowServing += 1;
    ticket!.remainingPatients = (ticket!.remainingPatients - 1).clamp(0, 999);
    ticket!.etaMinutes = (ticket!.etaMinutes - 5).clamp(5, 999);
    ticket!.updatedAgo = "à l'instant";
    notifyListeners();
  }

  void setUrgentMode(bool on) {
    if (ticket == null) return;
    _timer?.cancel();
    if (on) {
      urgentMode = true;
      ticket!.remainingPatients = 3;
      confirmSecondsLeft = 21;
      arrivalConfirmed = false;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        confirmSecondsLeft--;
        if (confirmSecondsLeft <= 0) {
          onCountdownEnd();
        } else {
          notifyListeners();
        }
      });
    } else {
      urgentMode = false;
      ticket!.remainingPatients = 6;
    }
    notifyListeners();
  }

  void confirmArrival() {
    _timer?.cancel();
    urgentMode = false;
    arrivalConfirmed = true;
    notifyListeners();
  }

  void onCountdownEnd() {
    _timer?.cancel();
    urgentMode = false;
    if (ticket == null) {
      notifyListeners();
      return;
    }
    final n = int.parse(ticket!.number.substring(2)) + 5;
    ticket!.number = 'A-$n';
    ticket!.position += 5;
    ticket!.remainingPatients += 5;
    ticket!.arrivalMinutes += 10;
    toastMessage = 'Ticket reculé de 5 places';
    toastDetail =
        'Nouveau créneau mis à jour : A-$n estimé à ${_fmt(ticket!.arrivalMinutes)}';
    notifyListeners();
  }

  void dismissToast() {
    toastMessage = null;
    toastDetail = null;
    notifyListeners();
  }

  void cedePlace() {
    if (ticket == null) return;
    ticket!.arrivalMinutes += 10;
    toastMessage = 'Place cédée (+10 min)';
    toastDetail = 'Nouvelle arrivée estimée : ${_fmt(ticket!.arrivalMinutes)}';
    notifyListeners();
  }

  void adjustTravel(int delta) {
    if (ticket == null) return;
    ticket!.travelMinutes = (ticket!.travelMinutes + delta).clamp(5, 90);
    notifyListeners();
  }

  void cancelTicket() {
    _timer?.cancel();
    ticket = null;
    urgentMode = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}