import '../../domain/entities/attendance_log.dart';
import '../../domain/repositories/attendance_repository.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  @override
  Future<List<AttendanceLog>> getAttendanceHistory(String employeeId) async {
    // Simulate a network call
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock data
    final today = DateTime.now();
    return [
      AttendanceLog(
        id: 'att1',
        date: today.subtract(const Duration(days: 2)),
        arrivalTime: DateTime(today.year, today.month, today.day, 8, 55),
        departureTime: DateTime(today.year, today.month, today.day, 17, 35),
        workedHours: 8.0,
        status: AttendanceStatus.onTime,
      ),
      AttendanceLog(
        id: 'att2',
        date: today.subtract(const Duration(days: 1)),
        arrivalTime: DateTime(today.year, today.month, today.day, 9, 15),
        departureTime: DateTime(today.year, today.month, today.day, 17, 30),
        workedHours: 7.5,
        status: AttendanceStatus.late,
      ),
      AttendanceLog(
        id: 'att3',
        date: today,
        arrivalTime: DateTime(today.year, today.month, today.day, 8, 58),
        departureTime: DateTime(today.year, today.month, today.day, 16, 30),
        workedHours: 7.0,
        status: AttendanceStatus.earlyDeparture,
      ),
    ];
  }
}
