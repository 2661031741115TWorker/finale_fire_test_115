// In file: lib/services/firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finale_fire_test_115/models/user_model.dart';
import 'package:finale_fire_test_115/models/quiz_model.dart';
import 'package:finale_fire_test_115/models/question_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- User Operations ---
  Future<void> createUser(String uid, String email) async {
    return await _db.collection('users').doc(uid).set({'email': email, 'role': 'user'});
  }

  Future<UserModel> getUser(String uid) async {
    var snapshot = await _db.collection('users').doc(uid).get();
    return UserModel.fromMap(snapshot.data()!, snapshot.id);
  }

  Future<void> updateUserData(String uid, Map<String, dynamic> data) {
    return _db.collection('users').doc(uid).update(data);
  }

  // --- Quiz Operations (for Admin) ---
  Stream<List<QuizModel>> getQuizzes() {
    return _db.collection('quizzes').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => QuizModel.fromMap(doc.data(), doc.id)).toList());
  }
  
  Future<DocumentReference> addQuiz(Map<String, dynamic> quizData) {
      return _db.collection('quizzes').add(quizData);
  }

  Future<void> updateQuiz(String quizId, Map<String, dynamic> quizData) {
      return _db.collection('quizzes').doc(quizId).update(quizData);
  }
   
  Future<void> deleteQuizWithQuestions(String quizId) async {
    final quizRef = _db.collection('quizzes').doc(quizId);
    final questionsSnapshot = await quizRef.collection('questions').get();
    
    final batch = _db.batch();
    for (var doc in questionsSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    await quizRef.delete();
  }

  // --- Question Operations ---
  Future<void> addQuestion(String quizId, Map<String, dynamic> questionData) {
    return _db.collection('quizzes').doc(quizId).collection('questions').add(questionData);
  }
  
  Stream<List<QuestionModel>> getQuestions(String quizId) {
    return _db.collection('quizzes').doc(quizId).collection('questions')
        .snapshots().map((snapshot) => snapshot.docs.map((doc) => QuestionModel.fromMap(doc.data(), doc.id)).toList());
  }
  
  // --- ฟังก์ชันใหม่สำหรับอัปเดตและลบคำถาม ---
  Future<void> updateQuestion(String quizId, String questionId, Map<String, dynamic> data) {
    return _db.collection('quizzes').doc(quizId).collection('questions').doc(questionId).update(data);
  }

  Future<void> deleteQuestion(String quizId, String questionId) {
    return _db.collection('quizzes').doc(quizId).collection('questions').doc(questionId).delete();
  }
  // ---------------------------------------------

  // --- Result Operations (for User) ---
  Future<void> saveResult(String userId, String quizId, String quizTitle, int score, int totalQuestions) async {
    await _db.collection('results').add({
      'userId': userId, 'quizId': quizId, 'quizTitle': quizTitle,
      'score': score, 'totalQuestions': totalQuestions,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}