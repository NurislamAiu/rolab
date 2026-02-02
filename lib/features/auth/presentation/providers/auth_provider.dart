import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;
  StreamSubscription<User?>? _userSubscription;
  User? _user;

  AuthProvider(this._authRepository) {
    _user = _authRepository.currentUser;
    _userSubscription = _authRepository.authStateChanges.listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  User? get user => _user;

  bool get isAuthenticated => _user != null;

  Future<void> signIn(String email, String password) async {
    try {
      await _authRepository.signInWithEmailAndPassword(email, password);
    } catch (e) {
      // обработка ошибок
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authRepository.signOut();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }
}
