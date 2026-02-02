import 'package:flutter/material.dart';
import '../../../attendance/domain/entities/attendance_log.dart';
import '../../../attendance/domain/usecases/get_attendance_history.dart';
import '../../domain/entities/employee_profile.dart';
import '../../domain/usecases/get_my_profile.dart';

enum DataState { initial, loading, loaded, error }

class EmployeeProvider with ChangeNotifier {
  final GetMyProfile getMyProfile;
  final GetAttendanceHistory getAttendanceHistory;

  EmployeeProvider({
    required this.getMyProfile,
    required this.getAttendanceHistory,
  });

  // State for profile
  DataState _profileState = DataState.initial;
  DataState get profileState => _profileState;
  EmployeeProfile? _profile;
  EmployeeProfile? get profile => _profile;

  // State for attendance history
  DataState _attendanceState = DataState.initial;
  DataState get attendanceState => _attendanceState;
  List<AttendanceLog> _attendanceHistory = [];
  List<AttendanceLog> get attendanceHistory => _attendanceHistory;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> fetchEmployeeProfile() async {
    try {
      _profileState = DataState.loading;
      notifyListeners();

      _profile = await getMyProfile();

      _profileState = DataState.loaded;
      notifyListeners();
    } catch (e) {
      _profileState = DataState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> fetchAttendanceHistory() async {
    if (profile == null) return;
    try {
      _attendanceState = DataState.loading;
      notifyListeners();

      _attendanceHistory = await getAttendanceHistory(profile!.id);

      _attendanceState = DataState.loaded;
      notifyListeners();
    } catch (e) {
      _attendanceState = DataState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
