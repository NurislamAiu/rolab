import '../entities/attendance_log.dart';
import '../repositories/attendance_repository.dart';

class GetAttendanceHistory {
  final AttendanceRepository repository;

  GetAttendanceHistory(this.repository);

  Future<List<AttendanceLog>> call(String employeeId) async {
    return await repository.getAttendanceHistory(employeeId);
  }
}
