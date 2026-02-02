import '../entities/attendance_log.dart';
import '../repositories/attendance_repository.dart';

class GetTodayAttendance {
  final AttendanceRepository repository;

  GetTodayAttendance(this.repository);

  Future<AttendanceLog?> call(String employeeId) async {
    return await repository.getTodayAttendance(employeeId);
  }
}
