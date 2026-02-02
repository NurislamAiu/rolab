import 'package:cloud_firestore/cloud_firestore.dart';
import 'package-intl/intl.dart';
import '../../domain/entities/attendance_log.dart';

class AttendanceLogModel extends AttendanceLog {
  const AttendanceLogModel({
    required super.id,
    required super.date,
    required super.arrivalTime,
    super.departureTime,
    required super.workedHours,
    required super.status,
  });

  factory AttendanceLogModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AttendanceLogModel(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      arrivalTime: (data['arrivalTime'] as Timestamp).toDate(),
      departureTime: data['departureTime'] != null ? (data['departureTime'] as Timestamp).toDate() : null,
      workedHours: (data['workedHours'] as num).toDouble(),
      status: AttendanceStatus.values.firstWhere((e) => e.toString() == 'AttendanceStatus.${data['status']}'),
    );
  }

  factory AttendanceLogModel.fromEntity(AttendanceLog entity) {
    return AttendanceLogModel(
      id: entity.id,
      date: entity.date,
      arrivalTime: entity.arrivalTime,
      departureTime: entity.departureTime,
      workedHours: entity.workedHours,
      status: entity.status,
    );
  }
  
  Map<String, dynamic> toFirestore() {
    return {
      'date': Timestamp.fromDate(date),
      'date_str': DateFormat('yyyy-MM-dd').format(date), // For easy querying
      'arrivalTime': Timestamp.fromDate(arrivalTime),
      'departureTime': departureTime != null ? Timestamp.fromDate(departureTime!) : null,
      'workedHours': workedHours,
      'status': status.name,
    };
  }
}
