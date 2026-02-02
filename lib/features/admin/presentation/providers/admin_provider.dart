import 'package:flutter/material.dart';
import '../../domain/entities/employee.dart';
import '../../domain/usecases/get_employees.dart';

enum AdminState { initial, loading, loaded, error }

class AdminProvider with ChangeNotifier {
  final GetEmployees getEmployees;

  AdminProvider({required this.getEmployees});

  AdminState _state = AdminState.initial;
  AdminState get state => _state;

  List<Employee> _employees = [];
  List<Employee> get employees => _employees;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  Future<void> fetchEmployees() async {
    try {
      _state = AdminState.loading;
      notifyListeners();

      _employees = await getEmployees();

      _state = AdminState.loaded;
      notifyListeners();
    } catch (e) {
      _state = AdminState.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
