import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../attendance/domain/entities/attendance_log.dart';
import '../providers/employee_provider.dart';

class EmployeeAttendanceScreen extends StatefulWidget {
  const EmployeeAttendanceScreen({super.key});

  @override
  State<EmployeeAttendanceScreen> createState() => _EmployeeAttendanceScreenState();
}

class _EmployeeAttendanceScreenState extends State<EmployeeAttendanceScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch history when the screen is first loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).fetchAttendanceHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance'),
      ),
      body: Consumer<EmployeeProvider>(
        builder: (context, provider, child) {
          if (provider.attendanceState == DataState.loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (provider.attendanceState == DataState.error) {
            return Center(child: Text(provider.errorMessage));
          } else if (provider.attendanceState == DataState.loaded) {
            return ListView.builder(
              itemCount: provider.attendanceHistory.length,
              itemBuilder: (context, index) {
                final log = provider.attendanceHistory[index];
                return ListTile(
                  title: Text(DateFormat.yMMMd().format(log.date)),
                  subtitle: Text(
                      'Arrival: ${log.arrivalTime != null ? DateFormat.Hm().format(log.arrivalTime!) : "N/A"}\n'
                      'Departure: ${log.departureTime != null ? DateFormat.Hm().format(log.departureTime!) : "N/A"}'),
                  trailing: Text(_statusToString(log.status)),
                );
              },
            );
          } else {
            return const Center(child: Text('No attendance data found.'));
          }
        },
      ),
    );
  }

  String _statusToString(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.onTime:
        return 'On Time';
      case AttendanceStatus.late:
        return 'Late';
      case AttendanceStatus.earlyDeparture:
        return 'Early Departure';
      case AttendanceStatus.absent:
        return 'Absent';
      default:
        return '';
    }
  }
}
