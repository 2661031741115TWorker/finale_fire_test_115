// In file: lib/screens/user/user_quiz_list_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finale_fire_test_115/models/quiz_model.dart';
import 'package:finale_fire_test_115/services/auth_service.dart';
import 'package:finale_fire_test_115/services/firestore_service.dart';
import 'package:finale_fire_test_115/screens/user/take_quiz_screen.dart';
import 'package:finale_fire_test_115/screens/user/edit_profile_screen.dart'; // <-- import ที่เพิ่มเข้ามา

class UserQuizListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final user = Provider.of<User?>(context);
    final authService = AuthService();

    String appName = 'cet115quiz';
    String studentId = appName.substring(3, 6);

    return Scaffold(
      appBar: AppBar(
        title: Text('Available Quizzes'),
        actions: <Widget>[
           Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(child: Text('CET QUIZ $studentId')),
          ),

          // ================ ส่วนที่เพิ่มเข้ามา ===================
          // ปุ่มสำหรับเปิดหน้า Edit Profile
          IconButton(
            icon: Icon(Icons.account_circle),
            tooltip: 'Edit Profile',
            color: Colors.black, // ทำให้ไอคอนเป็นสีขาว
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => EditProfileScreen())
              );
            },
          ),
          // =======================================================
          
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.black),
            icon: Icon(Icons.logout),
            label: Text('Logout'),
            onPressed: () async {
              await authService.signOut();
            },
          )
        ],
      ),
      body: StreamBuilder<List<QuizModel>>(
        stream: firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Something went wrong'));
          }
          final quizzes = snapshot.data ?? [];

          if(quizzes.isEmpty) {
              return Center(child: Text('No quizzes available at the moment.'));
          }

          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(quiz.title),
                  subtitle: Text(quiz.description),
                  trailing: Icon(Icons.arrow_forward_ios),
                  onTap: () {
                     Navigator.of(context).push(MaterialPageRoute(
                       builder: (context) => TakeQuizScreen(quizId: quiz.id, quizTitle: quiz.title, userId: user!.uid),
                     ));
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}