import 'package:equatable/equatable.dart';

enum AttendanceStatus { onTime, late, absent }

class AttendanceLog extends Equatable {
  final String id;
  final DateTime date;
  final DateTime arrivalTime;
  final DateTime? departureTime;
  final double workedHours;
  final AttendanceStatus status;

  const AttendanceLog({
    required this.id,
    required this.date,
    required this.arrivalTime,
    this.departureTime,
    required this.workedHours,
    required this.status,
  });

  AttendanceLog copyWith({
    String? id,
    DateTime? date,
    DateTime? arrivalTime,
    DateTime? departureTime,
    double? workedHours,
    AttendanceStatus? status,
  }) {
    return AttendanceLog(
      id: id ?? this.id,
      date: date ?? this.date,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      departureTime: departureTime ?? this.departureTime,
      workedHours: workedHours ?? this.workedHours,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [id, date, arrivalTime, departureTime, workedHours, status];
}
