import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  final String id;
  final String name;
  final String email;
  final Workplace workplace;
  final Schedule schedule;

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.workplace,
    required this.schedule,
  });

  @override
  List<Object?> get props => [id, name, email, workplace, schedule];
}

class Workplace extends Equatable {
    final double latitude;
    final double longitude;
    final double radius;

    const Workplace({
        required this.latitude,
        required this.longitude,
        required this.radius,
    });

    @override
    List<Object?> get props => [latitude, longitude, radius];
}

class Schedule extends Equatable {
    final String startTime;
    final String endTime;

    const Schedule({
        required this.startTime,
        required this.endTime,
    });

    @override
    List<Object?> get props => [startTime, endTime];
}
