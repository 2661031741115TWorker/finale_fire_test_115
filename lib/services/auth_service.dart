// In file: lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:finale_fire_test_115/services/firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  // สร้าง stream สำหรับเช็คสถานะ user
  Stream<User?> get user => _auth.authStateChanges();

  // Sign In
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Sign Up
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      User? user = result.user;

      if (user != null) {
        // สร้าง document สำหรับ user ใหม่ใน Firestore
        await _firestoreService.createUser(user.uid, email);
      }
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      return await _auth.signOut();
    } catch (e) {
      print(e.toString());
      return;
    }
  }

  // ================= ส่วนที่เพิ่มเข้ามา ===================
  // ฟังก์ชันใหม่สำหรับเปลี่ยนรหัสผ่าน
  Future<String> updatePassword(String newPassword) async {
    try {
      // ใช้ currentUser เพื่ออ้างอิงถึงผู้ใช้ที่กำลังล็อกอินอยู่
      await _auth.currentUser!.updatePassword(newPassword);
      return 'Success'; // คืนค่า 'Success' เมื่อสำเร็จ
    } on FirebaseAuthException catch (e) {
      // คืนค่า error message เพื่อนำไปแสดงผลบนหน้าจอ
      // เช่น อาจจะต้อง re-authenticate ก่อนเปลี่ยนรหัส
      return e.message ?? 'An unknown error occurred.';
    }
  }
  // =======================================================
}