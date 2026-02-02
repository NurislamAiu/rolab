import '../../domain/entities/employee.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.name,
    required super.email,
    required super.workplace,
    required super.schedule,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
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
