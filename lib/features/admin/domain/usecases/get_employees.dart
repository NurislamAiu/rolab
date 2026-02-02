import '../entities/employee.dart';
import '../repositories/admin_repository.dart';

class GetEmployees {
  final AdminRepository repository;

  GetEmployees(this.repository);

  Future<List<Employee>> call() async {
    return await repository.getEmployees();
  }
}
