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
    return EmployeeProfileModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      workplace: Workplace(
        latitude: json['workplace']['latitude'],
        longitude: json['workplace']['longitude'],
        radius: json['workplace']['radius'],
      ),
      schedule: Schedule(
        startTime: json['schedule']['startTime'],
        endTime: json['schedule']['endTime'],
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
