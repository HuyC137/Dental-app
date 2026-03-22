import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// [MỚI] Import thư viện Firebase
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // File này sinh ra sau khi chạy 'flutterfire configure'

// Import các Provider
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/appointment_provider.dart';

// Import các màn hình
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/home_screen.dart';

import 'core/notification_helper.dart';

void main() async {
  // [THAY ĐỔI 1] Thêm từ khóa 'async'
  WidgetsFlutterBinding.ensureInitialized(); // Bắt buộc phải có

  // [THAY ĐỔI 2] Khởi tạo Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await NotificationHelper.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
      ],
      child: const DentalApp(),
    ),
  );
}

class DentalApp extends StatelessWidget {
  const DentalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nha Khoa Booking',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return auth.isLoggedIn ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
