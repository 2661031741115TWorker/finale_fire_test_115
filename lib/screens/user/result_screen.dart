// In file: lib/screens/user/result_screen.dart

import 'package:flutter/material.dart';
import 'package:finale_fire_test_115/screens/wrapper.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int totalQuestions;

  ResultScreen({required this.score, required this.totalQuestions});

  @override
  Widget build(BuildContext context) {
    double percentage = (score / totalQuestions) * 100;

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Result'),
        // เอาปุ่ม Back ออกไป เพื่อป้องกันการย้อนกลับไปทำข้อสอบอีก
        automaticallyImplyLeading: false, 
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Quiz Completed!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 30),
              Text(
                'Your Score:',
                style: TextStyle(fontSize: 22),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              Text(
                '$score / $totalQuestions',
                style: TextStyle(fontSize: 72, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                textAlign: TextAlign.center,
              ),
              Text(
                '(${percentage.toStringAsFixed(1)}%)',
                 style: TextStyle(fontSize: 20, color: Colors.grey[600]),
                 textAlign: TextAlign.center,
              ),
              SizedBox(height: 50),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    textStyle: TextStyle(fontSize: 20),
                ),
                child: Text('Back to Home'),
                onPressed: () {
                  // กลับไปที่ Wrapper เพื่อให้แอปตัดสินใจใหม่ และล้างหน้าจอเก่าทิ้งทั้งหมด
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const Wrapper()),
                    (Route<dynamic> route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}