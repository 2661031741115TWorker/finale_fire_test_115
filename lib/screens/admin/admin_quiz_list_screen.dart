// In file: lib/screens/admin/admin_quiz_list_screen.dart

import 'package:flutter/material.dart';
import 'package:finale_fire_test_115/models/quiz_model.dart';
import 'package:finale_fire_test_115/services/firestore_service.dart';
import 'package:finale_fire_test_115/screens/admin/add_edit_quiz_screen.dart';

class AdminQuizListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    // ฟังก์ชันแสดง Dialog ยืนยันการลบ
    Future<void> _showDeleteDialog(QuizModel quiz) async {
        return showDialog(
            context: context,
            builder: (context) {
                return AlertDialog(
                    title: Text('Delete Quiz?'),
                    content: Text('Are you sure you want to delete "${quiz.title}" and all its questions? This cannot be undone.'),
                     actions: [
                        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Cancel')),
                        TextButton(
                           child: Text('DELETE', style: TextStyle(color: Colors.red)),
                           onPressed: () async {
                              await firestoreService.deleteQuizWithQuestions(quiz.id);
                              Navigator.of(context).pop();
                           },
                        ),
                    ],
                );
            }
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Quizzes'),
      ),
      body: StreamBuilder<List<QuizModel>>(
        stream: firestoreService.getQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Something went wrong. Please try again.'));
          }
          final quizzes = snapshot.data ?? [];

          // ================ นี่คือส่วนที่เพิ่มเข้ามา ===================
          // ตรวจสอบว่า list ของ quizzes ว่างเปล่าหรือไม่
          if (quizzes.isEmpty) {
            // ถ้าว่าง ให้แสดงข้อความที่เป็นมิตรและนำทางผู้ใช้
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.library_books_outlined, size: 80, color: Colors.grey),
                    SizedBox(height: 20),
                    Text(
                      'No Quizzes Found',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Press the "+" button to create the first quiz for your users.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            );
          }
          // ========================================================
          
          // ถ้า list ไม่ว่าง ให้แสดง ListView ตามปกติ
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              return Card(
                margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: ListTile(
                  title: Text(quiz.title),
                  subtitle: Text(quiz.description),
                   trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                           Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => AddEditQuizScreen(quiz: quiz),
                          ));
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeleteDialog(quiz),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add New Quiz',
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => AddEditQuizScreen(),
          ));
        },
      ),
    );
  }
}