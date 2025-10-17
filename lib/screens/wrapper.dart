import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finale_fire_test_115/models/user_model.dart'; // แก้ xxx
import 'package:finale_fire_test_115/services/firestore_service.dart'; // แก้ xxx
import 'package:finale_fire_test_115/screens/auth/login_screen.dart'; // แก้ xxx
import 'package:finale_fire_test_115/screens/admin/admin_dashboard_screen.dart'; // แก้ xxx
import 'package:finale_fire_test_115/screens/user/user_quiz_list_screen.dart'; // แก้ xxx

class Wrapper extends StatelessWidget {
  const Wrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<User?>(context);

    // ถ้ายังไม่ได้ล็อกอิน ให้ไปที่หน้า Login
    if (user == null) {
      return LoginScreen();
    } else {
      // ถ้าล็อกอินแล้ว ให้ไปดึงข้อมูล role จาก Firestore
      return FutureBuilder<UserModel>(
        future: FirestoreService().getUser(user.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          if (snapshot.hasError || !snapshot.hasData) {
            // กรณีเกิด Error หรือไม่พบข้อมูล
             return Scaffold(body: Center(child: Text("Error: Cannot load user data.")));
          }

          final userModel = snapshot.data!;
          
          // ตรวจสอบ role แล้วส่งไปหน้าจอที่ถูกต้อง
          if (userModel.role == 'admin') {
            return AdminDashboardScreen();
          } else {
            return UserQuizListScreen();
          }
        },
      );
    }
  }
}