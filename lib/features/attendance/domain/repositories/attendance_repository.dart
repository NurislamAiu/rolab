import '../entities/attendance_log.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceLog>> getAttendanceHistory(String employeeId);
  Future<AttendanceLog?> getTodayAttendance(String employeeId);
  Future<void> addAttendanceLog({required String employeeId, required AttendanceLog log});
  Future<void> updateAttendanceLog({required String employeeId, required AttendanceLog log});
}
