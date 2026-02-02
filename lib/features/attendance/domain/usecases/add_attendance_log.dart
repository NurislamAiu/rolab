import '../entities/attendance_log.dart';
import '../repositories/attendance_repository.dart';

class AddAttendanceLog {
  final AttendanceRepository repository;

  AddAttendanceLog(this.repository);

  Future<void> call({required String employeeId, required AttendanceLog log}) {
    return repository.addAttendanceLog(employeeId: employeeId, log: log);
  }
}
