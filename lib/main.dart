import 'package:background_fetch/background_fetch.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:rolab/background_service.dart';
import 'features/admin/presentation/screens/admin_home_screen.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/employee/presentation/screens/employee_home_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final authRepository = AuthRepositoryImpl(FirebaseAuth.instance);

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(authRepository),
      child: const MyApp(),
    ),
  );
  
  // Register the headless task
  BackgroundFetch.registerHeadlessTask(backgroundFetchHeadlessTask);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF8A70E2);
    const Color secondaryColor = Color(0xFF63C7EB);
    const Color tertiaryColor = Color(0xFFFFAA7A);
    const Color backgroundColor = Color(0xFFF8F9FD);

    return MaterialApp(
      title: 'Rolab',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: primaryColor,
          onPrimary: Colors.white,
          secondary: secondaryColor,
          onSecondary: Colors.white,
          tertiary: tertiaryColor,
          onTertiary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          background: backgroundColor,
          onBackground: Colors.grey.shade800,
          surface: Colors.white,
          onSurface: Colors.grey.shade800,
        ),
        scaffoldBackgroundColor: backgroundColor,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    if (authProvider.isAuthenticated && user != null) {
      // Проверяем email пользователя
      if (user.email == 'rolab@gmail.com') {
        return const AdminHomeScreen();
      } else {
        return EmployeeHomeScreen(employeeId: user.uid);
      }
    } else {
      return const LoginScreen();
    }
  }
}
