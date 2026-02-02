import 'dart:async';
import 'package:flutter/material.dart';
import '../../../attendance/domain/entities/attendance_log.dart';
import '../../../attendance/domain/usecases/add_attendance_log.dart';
import '../../../attendance/domain/usecases/get_attendance_history.dart';
import '../../../attendance/domain/usecases/get_today_attendance.dart';
import '../../../attendance/domain/usecases/update_attendance_log.dart';
import '../../domain/entities/employee_profile.dart';
import '../../domain/usecases/get_my_profile.dart';

enum DataState { initial, loading, loaded, error }

class EmployeeProvider with ChangeNotifier {
  final GetMyProfile getMyProfile;
  final GetAttendanceHistory getAttendanceHistory;
  final GetTodayAttendance getTodayAttendance;
  final AddAttendanceLog addAttendanceLog;
  final UpdateAttendanceLog updateAttendanceLog;
  final String employeeId;

  Timer? _timer;

  EmployeeProvider({
    required this.getMyProfile,
    required this.getAttendanceHistory,
    required this.addAttendanceLog,
    required this.getTodayAttendance,
    required this.updateAttendanceLog,
    required this.employeeId,
  }) {
    fetchEmployeeProfile();
  }

  // Profile
  DataState _profileState = DataState.initial;
  EmployeeProfile? _profile;
  String _errorMessage = '';
  DataState get profileState => _profileState;
  EmployeeProfile? get profile => _profile;
  String get errorMessage => _errorMessage;

  // Today's Log
  AttendanceLog? _todayLog;
  AttendanceLog? get todayLog => _todayLog;
  bool get isCheckedIn => _todayLog != null && _todayLog!.departureTime == null;

  // Timer
  Duration _workedDuration = Duration.zero;
  Duration get workedDuration => _workedDuration;
  
  // History
  DataState _attendanceState = DataState.initial;
  List<AttendanceLog> _attendanceHistory = [];
  DataState get attendanceState => _attendanceState;
  List<AttendanceLog> get attendanceHistory => _attendanceHistory;


  Future<void> fetchEmployeeProfile() async {
    try {
      _profileState = DataState.loading;
      notifyListeners();
      _profile = await getMyProfile(employeeId);
      if (_profile != null) {
        await fetchTodayAttendance();
      }
      _profileState = DataState.loaded;
    } catch (e) {
      _profileState = DataState.error;
      _errorMessage = e.toString();
    } finally {
      notifyListeners();
    }
  }

  Future<void> fetchTodayAttendance() async {
    if (profile == null) return;
    try {
      _todayLog = await getTodayAttendance(profile!.id);
      _updateTimer();
    } catch (e) {
      print("Could not fetch today's attendance: $e");
    } finally {
      notifyListeners();
    }
  }

  void _updateTimer() {
    _timer?.cancel();
    if (isCheckedIn) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        _workedDuration = DateTime.now().difference(_todayLog!.arrivalTime);
        notifyListeners();
      });
    } else if (_todayLog != null && _todayLog!.departureTime != null) {
       _workedDuration = _todayLog!.departureTime!.difference(_todayLog!.arrivalTime);
    } else {
       _workedDuration = Duration.zero;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
