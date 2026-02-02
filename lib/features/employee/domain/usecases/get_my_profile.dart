import '../entities/employee_profile.dart';
import '../repositories/employee_repository.dart';

class GetMyProfile {
  final EmployeeRepository repository;

  GetMyProfile(this.repository);

  Future<EmployeeProfile> call() async {
    return await repository.getMyProfile();
  }
}
