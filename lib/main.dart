import 'package:flutter/material.dart';
import 'screens/login.dart';
import 'screens/home.dart';
import 'screens/add_outlet.dart';
import 'screens/database.dart';
import 'screens/profile.dart';
import 'screens/checkin.dart';
import 'screens/riwayat.dart';
import 'screens/checkout.dart';




void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
