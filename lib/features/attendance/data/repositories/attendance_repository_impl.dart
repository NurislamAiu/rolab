import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/attendance_log.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../models/attendance_log_model.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final FirebaseFirestore _firestore;

  AttendanceRepositoryImpl(this._firestore);

  @override
  Future<List<AttendanceLog>> getAttendanceHistory(String employeeId) async {
    final snapshot = await _firestore
        .collection('employees')
        .doc(employeeId)
        .collection('attendance')
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map((doc) => AttendanceLogModel.fromFirestore(doc)).toList();
  }

  @override
  Future<AttendanceLog?> getTodayAttendance(String employeeId) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final snapshot = await _firestore
        .collection('employees')
        .doc(employeeId)
        .collection('attendance')
        .where('date_str', isEqualTo: today)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }
    return AttendanceLogModel.fromFirestore(snapshot.docs.first);
  }

  @override
  Future<void> addAttendanceLog({required String employeeId, required AttendanceLog log}) {
    final model = AttendanceLogModel.fromEntity(log);
    return _firestore
        .collection('employees')
        .doc(employeeId)
        .collection('attendance')
        .add(model.toFirestore());
  }
  
  @override
  Future<void> updateAttendanceLog({required String employeeId, required AttendanceLog log}) {
    final model = AttendanceLogModel.fromEntity(log);
    return _firestore
        .collection('employees')
        .doc(employeeId)
        .collection('attendance')
        .doc(log.id)
        .update(model.toFirestore());
  }
}
