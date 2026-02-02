import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/employee_profile.dart';
import '../../domain/repositories/employee_repository.dart';
import '../models/employee_profile_model.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final FirebaseFirestore _firestore;

  EmployeeRepositoryImpl(this._firestore);

  @override
  Future<EmployeeProfile> getMyProfile(String employeeId) async {
    try {
      // Ищем документ, у которого поле 'uid' равно ID залогиненного пользователя
      final querySnapshot = await _firestore
          .collection('employees')
          .where('uid', isEqualTo: employeeId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final docSnapshot = querySnapshot.docs.first;
        final data = docSnapshot.data();
        data['id'] = docSnapshot.id;
        
        return EmployeeProfileModel.fromJson(data);
      } else {
        throw Exception('Employee not found for the current user');
      }
    } catch (e) {
      print(e);
      rethrow;
    }
  }
}
