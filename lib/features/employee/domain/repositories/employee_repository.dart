import '../entities/employee_profile.dart';

abstract class EmployeeRepository {
  Future<EmployeeProfile> getMyProfile(String employeeId);
}
