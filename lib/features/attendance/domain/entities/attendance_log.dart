import 'package:equatable/equatable.dart';

enum AttendanceStatus { onTime, late, earlyDeparture, absent }

class AttendanceLog extends Equatable {
  final String id;
  final DateTime date;
  final DateTime? arrivalTime;
  final DateTime? departureTime;
  final double workedHours;
  final AttendanceStatus status;

  const AttendanceLog({
    required this.id,
    required this.date,
    this.arrivalTime,
    this.departureTime,
    required this.workedHours,
    required this.status,
  });

  @override
  List<Object?> get props => [id, date, arrivalTime, departureTime, workedHours, status];
}
