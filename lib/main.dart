import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Khởi tạo API service (load token từ storage)

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fellow4U',
      theme: ThemeData(
        primaryColor: Color(0xFF00C9A7),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF00C9A7),
          primary: Color(0xFF00C9A7),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
          ),
        ),
        fontFamily: 'Roboto',
      ),
      home: SplashScreen(),
    );
  }
}