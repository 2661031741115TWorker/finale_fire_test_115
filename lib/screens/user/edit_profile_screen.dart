// In file: lib/screens/user/edit_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:finale_fire_test_115/services/auth_service.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();
  
  // Controller สำหรับรับค่าและล้างค่าใน TextFormField
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isLoading = false; // State สำหรับควบคุมการแสดง loading

  @override
  void dispose() {
    // อย่าลืม dispose controller เมื่อ Widget ถูกทำลาย
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
  
  // ฟังก์ชันที่ทำงานเมื่อกดปุ่ม "Update Password"
  Future<void> _changePassword() async {
    // ตรวจสอบข้อมูลในฟอร์มทั้งหมดก่อน
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true); // เริ่มแสดง loading

      String result = await _authService.updatePassword(_newPasswordController.text);
      
      setState(() => _isLoading = false); // หยุดแสดง loading

      // แสดง SnackBar แจ้งผลลัพธ์
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result == 'Success' ? 'Password updated successfully!' : result),
          backgroundColor: result == 'Success' ? Colors.green : Colors.red,
        ),
      );
      
      // ถ้าสำเร็จ ให้ล้างค่าในฟอร์ม
      if(result == 'Success'){
         _newPasswordController.clear();
         _confirmPasswordController.clear();
         FocusScope.of(context).unfocus(); // ซ่อนคีย์บอร์ด
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Change Password',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              SizedBox(height: 16),
              Text('Signed in as: ${currentUser?.email ?? '...'}'),
              SizedBox(height: 24),
              TextFormField(
                controller: _newPasswordController,
                decoration: InputDecoration(
                  labelText: 'New Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (val) => val!.length < 6 ? 'Password must be at least 6 characters' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordController,
                decoration: InputDecoration(
                  labelText: 'Confirm New Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (val) {
                  if (val != _newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
                // ถ้ากำลังโหลด ให้ disable ปุ่ม, ถ้าไม่ ให้เรียกฟังก์ชัน _changePassword
                onPressed: _isLoading ? null : _changePassword,
                // ถ้ากำลังโหลด ให้แสดงวงกลมหมุนๆ, ถ้าไม่ ให้แสดงข้อความ
                child: _isLoading 
                    ? SizedBox(
                        height: 24, 
                        width: 24, 
                        child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3,)
                      )
                    : Text('Update Password'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}