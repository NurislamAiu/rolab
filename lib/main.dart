import 'package:flutter/material.dart';
import 'features/auth/presentation/screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // A more precise color palette extracted from the logo
    const Color primaryColor = Color(0xFF8A70E2);   // The main violet
    const Color secondaryColor = Color(0xFF63C7EB);  // The cyan/blue
    const Color tertiaryColor = Color(0xFFFFAA7A);   // The orange/peach accent
    const Color backgroundColor = Color(0xFFF8F9FD); // A very light, clean background

    return MaterialApp(
      title: 'Rolab',
      theme: ThemeData(
        useMaterial3: true,
        // We are now creating a more explicit ColorScheme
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
        scaffoldBackgroundColor: backgroundColor, // Set the default background for all scaffolds
      ),
      home: const LoginScreen(),
    );
  }
}
