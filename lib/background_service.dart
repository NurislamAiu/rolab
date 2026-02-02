import 'package:background_fetch/background_fetch.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:rolab/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:rolab/features/attendance/data/services/location_service.dart';
import 'package:rolab/features/attendance/domain/entities/attendance_log.dart';
import 'package:rolab/features/employee/data/repositories/employee_repository_impl.dart';

// This "Headless Task" is run when the app is terminated.
void backgroundFetchHeadlessTask(HeadlessTask task) async {
  String taskId = task.taskId;
  bool isTimeout = task.timeout;
  if (isTimeout) {
    // This task has exceeded its allowed running-time.
    // You must stop what you're doing and immediately call `finish(taskId)`.
    print("[BackgroundFetch] Headless task timed-out: $taskId");
    BackgroundFetch.finish(taskId);
    return;
  }
  print('[BackgroundFetch] Headless event received.');
  // Do your work here...
  await _performBackgroundCheck();

  BackgroundFetch.finish(taskId);
}

Future<void> _performBackgroundCheck() async {
  print('[BackgroundFetch] Performing background check...');
  // Initialize Firebase
  await Firebase.initializeApp();
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Check if user is logged in
  final User? user = auth.currentUser;
  if (user == null) {
    print('[BackgroundFetch] No user logged in. Stopping.');
    return;
  }

  final employeeRepo = EmployeeRepositoryImpl(firestore);
  final attendanceRepo = AttendanceRepositoryImpl(firestore);
  final locationService = LocationService();

  try {
    // 1. Get Employee Profile with Schedule
    final profile = await employeeRepo.getMyProfile(user.uid);
    final now = DateTime.now();
    
    // Parse schedule times for today
    final scheduleStartTimeParts = profile.schedule.startTime.split(':');
    final scheduleEndTimeParts = profile.schedule.endTime.split(':');
    final scheduleStart = DateTime(now.year, now.month, now.day, int.parse(scheduleStartTimeParts[0]), int.parse(scheduleStartTimeParts[1]));
    final scheduleEnd = DateTime(now.year, now.month, now.day, int.parse(scheduleEndTimeParts[0]), int.parse(scheduleEndTimeParts[1]));

    // 2. Get Today's Attendance Log
    final todayLog = await attendanceRepo.getTodayAttendance(profile.id);
    final bool isCheckedIn = todayLog != null && todayLog.departureTime == null;

    // 3. Determine if we are in a check-in or check-out window
    final isCheckInWindow = now.isAfter(scheduleStart.subtract(const Duration(minutes: 30))) && now.isBefore(scheduleStart.add(const Duration(hours: 2)));
    final isCheckOutWindow = now.isAfter(scheduleEnd.subtract(const Duration(minutes: 30))) && now.isAfter(scheduleStart);

    if (!isCheckInWindow && !isCheckOutWindow) {
      print('[BackgroundFetch] Not within a check-in or check-out window. Skipping.');
      return;
    }

    // 4. Get Current Location & Check Geofence
    final position = await locationService.getCurrentPosition();
    final distance = locationService.getDistanceBetween(
      position.latitude,
      position.longitude,
      profile.workplace.latitude,
      profile.workplace.longitude,
    );
    
    final bool isInGeofence = distance <= profile.workplace.radius;

    // 5. Apply Logic
    if (isCheckInWindow && !isCheckedIn && isInGeofence) {
      print('[BackgroundFetch] User is in geofence during check-in window. Checking in...');
      final newLog = AttendanceLog(
        id: '', // Firestore will generate
        date: now,
        arrivalTime: now,
        status: AttendanceStatus.onTime, // You can add logic for "late" status
        workedHours: 0,
      );
      await attendanceRepo.addAttendanceLog(employeeId: profile.id, log: newLog);
      print('[BackgroundFetch] Check-in successful.');
    } else if (isCheckOutWindow && isCheckedIn && !isInGeofence) {
      print('[BackgroundFetch] User has left geofence during check-out window. Checking out...');
      final updatedLog = todayLog.copyWith(
        departureTime: now,
        workedHours: now.difference(todayLog.arrivalTime).inHours.toDouble(),
      );
      await attendanceRepo.updateAttendanceLog(employeeId: profile.id, log: updatedLog);
       print('[BackgroundFetch] Check-out successful.');
    } else {
       print('[BackgroundFetch] Conditions not met. Status: isCheckedIn: $isCheckedIn, isInGeofence: $isInGeofence, isCheckInWindow: $isCheckInWindow, isCheckOutWindow: $isCheckOutWindow');
    }

  } catch (e) {
    print('[BackgroundFetch] Error: $e');
  }
}
