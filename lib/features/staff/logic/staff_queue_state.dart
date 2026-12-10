import 'package:equatable/equatable.dart';

import '../data/data/models/staff_models.dart';

class StaffQueueState extends Equatable {
  final String clinicId;
  final List<QueuePatient> waitingList;
  final QueuePatient? currentPatient;
  final bool isPaused;
  final bool isOffline;
  final int pendingSyncCount;
  final int servedTodayCount;
  final int walkInCount;
  final int absentCount;
  final bool isLoading;
  final String? feedbackMessage;
  final bool feedbackSuccess;

  const StaffQueueState({
    this.clinicId = 'clinic_benali',
    this.waitingList = const [],
    this.currentPatient,
    this.isPaused = false,
    this.isOffline = false,
    this.pendingSyncCount = 0,
    this.servedTodayCount = 0,
    this.walkInCount = 0,
    this.absentCount = 0,
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSuccess = true,
  });

  StaffQueueState copyWith({
    String? clinicId,
    List<QueuePatient>? waitingList,
    QueuePatient? currentPatient,
    bool clearCurrentPatient = false,
    bool? isPaused,
    bool? isOffline,
    int? pendingSyncCount,
    int? servedTodayCount,
    int? walkInCount,
    int? absentCount,
    bool? isLoading,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackSuccess,
  }) {
    return StaffQueueState(
      clinicId: clinicId ?? this.clinicId,
      waitingList: waitingList ?? this.waitingList,
      currentPatient: clearCurrentPatient
          ? null
          : (currentPatient ?? this.currentPatient),
      isPaused: isPaused ?? this.isPaused,
      isOffline: isOffline ?? this.isOffline,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      servedTodayCount: servedTodayCount ?? this.servedTodayCount,
      walkInCount: walkInCount ?? this.walkInCount,
      absentCount: absentCount ?? this.absentCount,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackSuccess: feedbackSuccess ?? this.feedbackSuccess,
    );
  }

  @override
  List<Object?> get props => [
    clinicId,
    waitingList,
    currentPatient,
    isPaused,
    isOffline,
    pendingSyncCount,
    servedTodayCount,
    walkInCount,
    absentCount,
    isLoading,
    feedbackMessage,
    feedbackSuccess,
  ];
}
