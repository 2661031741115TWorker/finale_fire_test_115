// In file: lib/screens/admin/admin_dashboard_screen.dart

// ================ นี่คือบรรทัดที่แก้ไขครับ =====================
import 'dart:async'; // แก้จาก 'dart.async' เป็น 'dart:async'
// =============================================================
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:finale_fire_test_115/services/auth_service.dart';
import 'package:finale_fire_test_115/screens/admin/admin_quiz_list_screen.dart';
import 'package:finale_fire_test_115/screens/admin/statistics_screen.dart';
import 'package:finale_fire_test_115/screens/user/edit_profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AuthService _auth = AuthService();
  
  int _userCount = 0;
  int _quizCount = 0;
  
  late StreamSubscription<QuerySnapshot> _userSubscription;
  late StreamSubscription<QuerySnapshot> _quizSubscription;

  @override
  void initState() {
    super.initState();
    _userSubscription = FirebaseFirestore.instance.collection('users')
        .snapshots().listen((snapshot) {
            if (mounted) {
              setState(() {
                _userCount = snapshot.docs.length;
              });
            }
        });

    _quizSubscription = FirebaseFirestore.instance.collection('quizzes')
        .snapshots().listen((snapshot) {
            if (mounted) {
              setState(() {
                _quizCount = snapshot.docs.length;
              });
            }
        });
  }

  @override
  void dispose() {
    _userSubscription.cancel();
    _quizSubscription.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    String appName = 'cet115quiz'; 
    String studentId = appName.substring(3, 6);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Dashboard'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(child: Text('CET QUIZ $studentId')),
          ),
          IconButton(
            icon: Icon(Icons.account_circle),
            tooltip: 'Edit Profile',
            color: Colors.black,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => EditProfileScreen())
              );
            },
          ),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Colors.black),
            icon: Icon(Icons.logout),
            label: Text('Logout'),
            onPressed: () async {
              await _auth.signOut();
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildDashboardCard('Users', _userCount.toString(), Icons.people)
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildDashboardCard('Quizzes', _quizCount.toString(), Icons.question_answer)
                  ),
                ],
              ),
              SizedBox(height: 32),
              _buildMenuItem(
                context, 
                'Manage Quizzes', 
                'Create, edit, delete',
                Icons.list_alt,
                () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => AdminQuizListScreen()))
              ),
              SizedBox(height: 16),
              _buildMenuItem(
                context, 
                'View Statistics', 
                'Scores and performance',
                Icons.bar_chart,
                () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => StatisticsScreen()))
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard(String title, String value, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.indigo),
            SizedBox(height: 8),
            Text(title, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, String title, String subtitle, IconData icon, VoidCallback onTap) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
            contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            leading: Icon(icon, size: 30, color: Theme.of(context).primaryColor),
            title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(subtitle),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: onTap,
        ),
      );
  }
}