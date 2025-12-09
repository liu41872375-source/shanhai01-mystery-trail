import 'package:flutter/material.dart';
import 'services/database_service.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化服务
  await DatabaseService.init();
  await AuthService.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mystery Trail',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 现代神秘风格 - 深色紫蓝渐变主题
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.dark(
          primary: const Color(0xFF9C27B0), // 紫色
          secondary: const Color(0xFF2196F3), // 蓝色
          surface: const Color(0xFF1A1A2E),
          onSurface: Colors.white,
          tertiary: const Color(0xFFFFD700), // 金色强调
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F1E),
        cardTheme: CardThemeData(
          color: const Color(0xFF1A1A2E),
          elevation: 8,
          shadowColor: const Color(0xFF9C27B0).withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A2E),
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF9C27B0),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: AuthService.isLoggedIn() 
          ? const HomeScreen()
          : const LoginScreen(),
    );
  }
}
