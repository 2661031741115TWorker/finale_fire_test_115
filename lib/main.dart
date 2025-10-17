// ในไฟล์ lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
// เพิ่ม import นี้เข้ามา
import 'package:firebase_app_check/firebase_app_check.dart'; 

import 'package:finale_fire_test_115/services/auth_service.dart'; // แก้ xxx
import 'package:finale_fire_test_115/screens/wrapper.dart';     // แก้ xxx

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // --- เพิ่มโค้ดส่วนนี้เข้าไป ---
  // นี่คือคำสั่งให้เปิดใช้งาน App Check
  // ในโหมด debug, มันจะพิมพ์ "Debug Token" ออกมาใน Console
  await FirebaseAppCheck.instance.activate(
    // คุณสามารถเปลี่ยนเป็น .playIntegrity ในโหมด Production
    androidProvider: AndroidProvider.debug, 
  );
  // -------------------------

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ใช้ StreamProvider เพื่อคอย "ฟัง" สถานะการล็อกอินตลอดเวลา
    return StreamProvider<User?>.value(
      value: AuthService().user,
      initialData: null,
      child: MaterialApp(
        title: 'CET Quiz App',
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const Wrapper(), // Wrapper จะเป็นตัวตัดสินใจว่าจะแสดงหน้าไหน
      ),
    );
  }
}
