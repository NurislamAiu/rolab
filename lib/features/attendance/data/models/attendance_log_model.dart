import '../../domain/entities/attendance_log.dart';

class AttendanceLogModel extends AttendanceLog {
  const AttendanceLogModel({
    required super.id,
    required super.date,
    super.arrivalTime,
    super.departureTime,
    required super.workedHours,
    required super.status,
  });

  factory AttendanceLogModel.fromJson(Map<String, dynamic> json) {
    return AttendanceLogModel(
      id: json['id'],
      date: DateTime.parse(json['date']),
      arrivalTime: json['arrivalTime'] != null ? DateTime.parse(json['arrivalTime']) : null,
      departureTime: json['departureTime'] != null ? DateTime.parse(json['departureTime']) : null,
      workedHours: (json['workedHours'] as num).toDouble(),
      status: AttendanceStatus.values.firstWhere((e) => e.toString() == 'AttendanceStatus.${json['status']}'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'arrivalTime': arrivalTime?.toIso8601String(),
      'departureTime': departureTime?.toIso8601String(),
      'workedHours': workedHours,
      'status': status.toString().split('.').last,
    };
  }
}
