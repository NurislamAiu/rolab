import '../entities/attendance_log.dart';
import '../repositories/attendance_repository.dart';

class UpdateAttendanceLog {
  final AttendanceRepository repository;

  UpdateAttendanceLog(this.repository);

  Future<void> call({required String employeeId, required AttendanceLog log}) {
    return repository.updateAttendanceLog(employeeId: employeeId, log: log);
  }
}
