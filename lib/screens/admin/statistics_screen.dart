// In file: lib/screens/admin/statistics_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // แพ็กเกจสำหรับจัดรูปแบบวันที่

class StatisticsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scores and Performance'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // ดึงข้อมูลจาก collection 'results' และเรียงลำดับตามเวลาล่าสุด
        stream: FirebaseFirestore.instance
            .collection('results')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('An error occurred.'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No results found yet.'));
          }

          final results = snapshot.data!.docs;

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final resultData = results[index].data() as Map<String, dynamic>;
              
              // ดึงข้อมูลและจัดการค่าที่อาจจะเป็น null
              final String quizTitle = resultData['quizTitle'] ?? 'Unknown Quiz';
              final String userId = resultData['userId'] ?? 'Unknown User'; // ในอนาคตสามารถดึงชื่อ user มาแสดงได้
              final int score = resultData['score'] ?? 0;
              final int totalQuestions = resultData['totalQuestions'] ?? 0;
              final Timestamp timestamp = resultData['timestamp'];
              
              // จัดรูปแบบวันที่ให้อ่านง่าย
              final String formattedDate = timestamp != null
                  ? DateFormat('d MMM yyyy, hh:mm a').format(timestamp.toDate())
                  : 'No date';
              
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('$score/$totalQuestions'),
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                  title: Text(
                    quizTitle,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                   subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Text('User ID: ${userId.substring(0, 10)}...'), // แสดงแค่ 10 ตัวอักษรแรก
                       Text('Submitted on: $formattedDate'),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}