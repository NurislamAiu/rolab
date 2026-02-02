import '../entities/employee.dart';

abstract class AdminRepository {
  Future<List<Employee>> getEmployees();
}
