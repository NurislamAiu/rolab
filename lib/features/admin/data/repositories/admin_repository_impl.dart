import '../../domain/entities/employee.dart';
import '../../domain/repositories/admin_repository.dart';

class AdminRepositoryImpl implements AdminRepository {
  @override
  Future<List<Employee>> getEmployees() async {
    // Simulate a network call
    await Future.delayed(const Duration(seconds: 1));

    // Mock data
    return [
      const Employee(
        id: '1',
        name: 'John Doe',
        email: 'john.doe@example.com',
        workplace: Workplace(latitude: 37.7749, longitude: -122.4194, radius: 100),
        schedule: Schedule(startTime: '09:00', endTime: '17:00'),
      ),
      const Employee(
        id: '2',
        name: 'Jane Smith',
        email: 'jane.smith@example.com',
        workplace: Workplace(latitude: 34.0522, longitude: -118.2437, radius: 150),
        schedule: Schedule(startTime: '08:30', endTime: '16:30'),
      ),
    ];
  }
}
