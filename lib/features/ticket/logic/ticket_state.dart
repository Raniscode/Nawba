import 'package:equatable/equatable.dart';

import '../data/models/active_ticket.dart';

class TicketState extends Equatable {
  final ActiveTicket? ticket;
  final bool isLoading;
  final bool urgentMode;
  final int confirmSecondsLeft;
  final bool arrivalConfirmed;
  final String? toastMessage;
  final String? toastDetail;

  const TicketState({
    this.ticket,
    this.isLoading = false,
    this.urgentMode = false,
    this.confirmSecondsLeft = 21,
    this.arrivalConfirmed = false,
    this.toastMessage,
    this.toastDetail,
  });

  static String formatMinutes(int m) {
    final normalized = ((m % 1440) + 1440) % 1440;
    final hours = (normalized ~/ 60).toString().padLeft(2, '0');
    final minutes = (normalized % 60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  String get leaveAt {
    if (ticket == null) return '--:--';
    return formatMinutes(ticket!.arrivalMinutes - ticket!.travelMinutes);
  }

  TicketState copyWith({
    ActiveTicket? ticket,
    bool clearTicket = false,
    bool? isLoading,
    bool? urgentMode,
    int? confirmSecondsLeft,
    bool? arrivalConfirmed,
    String? toastMessage,
    String? toastDetail,
    bool clearToast = false,
  }) {
    return TicketState(
      ticket: clearTicket ? null : (ticket ?? this.ticket),
      isLoading: isLoading ?? this.isLoading,
      urgentMode: urgentMode ?? this.urgentMode,
      confirmSecondsLeft: confirmSecondsLeft ?? this.confirmSecondsLeft,
      arrivalConfirmed: arrivalConfirmed ?? this.arrivalConfirmed,
      toastMessage: clearToast ? null : (toastMessage ?? this.toastMessage),
      toastDetail: clearToast ? null : (toastDetail ?? this.toastDetail),
    );
  }

  @override
  List<Object?> get props => [
    ticket,
    isLoading,
    urgentMode,
    confirmSecondsLeft,
    arrivalConfirmed,
    toastMessage,
    toastDetail,
  ];
}
