import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgentNotificationsScreen extends StatelessWidget {
  const AgentNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // هنا يمكن إضافة عرض الإشعارات
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: const Center(
        child: Text('Notifications screen content goes here'),
      ),
    );
  }
}
