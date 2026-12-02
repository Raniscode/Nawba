class ActiveTicket {
  String clinicName;
  String specialty;
  String number;
  int nowServing;
  int position;
  int totalInQueue;
  int remainingPatients;
  int etaMinutes;
  int travelMinutes;
  int arrivalMinutes;
  String updatedAgo;

  ActiveTicket({
    required this.clinicName,
    required this.specialty,
    required this.number,
    required this.nowServing,
    required this.position,
    required this.totalInQueue,
    required this.remainingPatients,
    required this.etaMinutes,
    required this.travelMinutes,
    required this.arrivalMinutes,
    required this.updatedAgo,
  });
}