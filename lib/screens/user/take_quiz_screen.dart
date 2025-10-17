// In file: lib/screens/user/take_quiz_screen.dart

import 'package:flutter/material.dart';
import 'package:finale_fire_test_115/models/question_model.dart';
import 'package:finale_fire_test_115/services/firestore_service.dart';
import 'package:finale_fire_test_115/screens/user/result_screen.dart';

class TakeQuizScreen extends StatefulWidget {
  final String quizId;
  final String quizTitle;
  final String userId;

  TakeQuizScreen({
    required this.quizId, 
    required this.quizTitle, 
    required this.userId
  });

  @override
  _TakeQuizScreenState createState() => _TakeQuizScreenState();
}

class _TakeQuizScreenState extends State<TakeQuizScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _currentQuestionIndex = 0;
  int _score = 0;
  List<QuestionModel> _questions = [];
  int? _selectedOptionIndex; // เก็บคำตอบที่ผู้ใช้เลือกในข้อปัจจุบัน
  bool _isLoading = true; // เพิ่ม state สำหรับการโหลดคำถามครั้งแรก

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  // ฟังก์ชันสำหรับดึงคำถามครั้งเดียวตอนเริ่ม
  Future<void> _loadQuestions() async {
    // ใช้ .first เพื่อดึงข้อมูลจาก Stream แค่ครั้งเดียว
    var questions = await _firestoreService.getQuestions(widget.quizId).first;
    setState(() {
      _questions = questions;
      _isLoading = false;
    });
  }

  void _nextQuestion() {
    // 1. ตรวจคำตอบของข้อปัจจุบัน
    if (_selectedOptionIndex == _questions[_currentQuestionIndex].correctOptionIndex) {
      setState(() {
        _score++;
      });
    }

    // 2. ตรวจว่าเป็นข้อสุดท้ายหรือไม่
    if (_currentQuestionIndex < _questions.length - 1) {
      // ไปยังข้อถัดไป
      setState(() {
        _currentQuestionIndex++;
        _selectedOptionIndex = null; // รีเซ็ตคำตอบที่เลือกสำหรับข้อใหม่
      });
    } else {
      // สิ้นสุดการทำข้อสอบ
      _finishQuiz();
    }
  }

  void _finishQuiz() {
    // 3. บันทึกผลคะแนนลง Firebase
    _firestoreService.saveResult(
      widget.userId,
      widget.quizId,
      widget.quizTitle,
      _score,
      _questions.length
    );

    // 4. นำทางไปยังหน้าผลลัพธ์ และล้างหน้าจอเก่าทิ้ง
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ResultScreen(
          score: _score, 
          totalQuestions: _questions.length
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.quizTitle),
      ),
      body: _isLoading 
        ? Center(child: CircularProgressIndicator())
        : _questions.isEmpty
          ? Center(child: Text('This quiz has no questions yet.'))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Question ${_currentQuestionIndex + 1}/${_questions.length}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _questions[_currentQuestionIndex].questionText,
                      style: TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 20),
                  // สร้าง List ของตัวเลือก
                  ...List.generate(_questions[_currentQuestionIndex].options.length, (index) {
                    return Card(
                      color: _selectedOptionIndex == index 
                               ? Colors.indigo.withOpacity(0.3) 
                               : null,
                      child: ListTile(
                        title: Text(_questions[_currentQuestionIndex].options[index]),
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        onTap: () {
                          setState(() {
                              _selectedOptionIndex = index;
                          });
                        },
                      ),
                    );
                  }),
                  Spacer(),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      textStyle: TextStyle(fontSize: 18)
                    ),
                    child: Text(_currentQuestionIndex < _questions.length - 1 ? 'Next Question' : 'Submit'),
                    // ปุ่มจะกดได้ก็ต่อเมื่อผู้ใช้เลือกคำตอบแล้ว
                    onPressed: _selectedOptionIndex == null ? null : _nextQuestion,
                  ),
                ],
              ),
            ),
    );
  }
}