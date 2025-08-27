import 'package:flutter/material.dart';
import 'login.dart';
import 'register.dart';
import 'testing.dart';
import 'user_menu.dart';
import 'chatbot.dart';
import 'user_history.dart';
import 'admin_monitor.dart';
import 'admin_counselling.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login',
      routes: {
        '/register': (context) => const RegisterPage(),
        '/login': (context) => const LoginPage(),
        '/user_menu': (context) => const UserMenuPage(),
        '/chatbot': (context) => const ChatbotPage(),
        '/user_history': (context) => const UserHistoryPage(),
        '/admin_monitor': (context) => const MonitorScreen(),
        '/testing': (context) => const TestingPage(),
        '/counselling': (context) => const AdminCounsellingPage(),
      },
    );
  }
}
