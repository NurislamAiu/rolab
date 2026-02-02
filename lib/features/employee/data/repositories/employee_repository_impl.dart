import '../../domain/entities/employee_profile.dart';
import '../../domain/repositories/employee_repository.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  @override
  Future<EmployeeProfile> getMyProfile() async {
    // Simulate a network call
    await Future.delayed(const Duration(seconds: 1));

    // Mock data for a logged-in employee
    return const EmployeeProfile(
      id: 'emp_001',
      name: 'Alice Johnson',
      email: 'alice.j@example.com',
      workplace: Workplace(latitude: 40.7128, longitude: -74.0060, radius: 120),
      schedule: Schedule(startTime: '09:00', endTime: '17:30'),
    );
  }
}
