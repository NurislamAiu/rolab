import '../../domain/entities/employee_profile.dart';

class EmployeeProfileModel extends EmployeeProfile {
  const EmployeeProfileModel({
    required super.id,
    required super.name,
    required super.email,
    required super.workplace,
    required super.schedule,
  });

  factory EmployeeProfileModel.fromJson(Map<String, dynamic> json) {
    // Helper function to safely get values from the map
    T safeGet<T>(String key, T defaultValue) {
      return json[key] is T ? json[key] : defaultValue;
    }
    
    // Safely parse nested maps
    final workplaceData = json['workplace'] is Map<String, dynamic> ? json['workplace'] : <String, dynamic>{};
    final scheduleData = json['schedule'] is Map<String, dynamic> ? json['schedule'] : <String, dynamic>{};

    return EmployeeProfileModel(
      id: safeGet('id', ''),
      name: safeGet('name', 'No Name'),
      email: safeGet('email', 'No Email'),
      workplace: Workplace(
        latitude: (workplaceData['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (workplaceData['longitude'] as num?)?.toDouble() ?? 0.0,
        radius: (workplaceData['radius'] as num?)?.toDouble() ?? 0.0,
      ),
      schedule: Schedule(
        startTime: (scheduleData['startTime'] as String?) ?? 'N/A',
        endTime: (scheduleData['endTime'] as String?) ?? 'N/A',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'workplace': {
        'latitude': workplace.latitude,
        'longitude': workplace.longitude,
        'radius': workplace.radius,
      },
      'schedule': {
        'startTime': schedule.startTime,
        'endTime': schedule.endTime,
      },
    };
  }
}
