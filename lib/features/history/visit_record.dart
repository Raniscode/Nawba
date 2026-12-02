enum VisitStatus { done, cancelled, released }

class VisitRecord {
  final String clinic;
  final String specialty;
  final String ticket;
  final String dateLabel;
  final String detail;
  final VisitStatus status;
  final bool inThisMonth;

  const VisitRecord({
    required this.clinic,
    required this.specialty,
    required this.ticket,
    required this.dateLabel,
    required this.detail,
    required this.status,
    required this.inThisMonth,
  });
}