import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PerformanceReviewScreen extends StatefulWidget {
  const PerformanceReviewScreen({super.key});

  @override
  State<PerformanceReviewScreen> createState() => _PerformanceReviewScreenState();
}

class _PerformanceReviewScreenState extends State<PerformanceReviewScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool loading = true;
  List<Map<String, dynamic>> performanceList = [];

  @override
  void initState() {
    super.initState();
    _fetchPerformanceData();
  }

  Future<void> _fetchPerformanceData() async {
    try {
      final usersSnapshot = await _firestore
          .collection('users')
          .where('role', whereIn: ['agent', 'chef_groupe'])
          .get();

      List<Map<String, dynamic>> tempList = [];

      for (var userDoc in usersSnapshot.docs) {
        final userId = userDoc.id;
        final userData = userDoc.data();

        final reportsSnapshot = await _firestore
            .collection('reports')
            .where('user_id', isEqualTo: userId)
            .get();

        final schedulesSnapshot = await _firestore
            .collection('schedules')
            .where('agent_id', isEqualTo: userId)
            .get();

        final totalReports = reportsSnapshot.size;
        final totalShifts = schedulesSnapshot.size;

        tempList.add({
          'name': userData['name'] ?? 'Unnamed',
          'role': userData['role'] ?? '',
          'reports': totalReports,
          'shifts': totalShifts,
        });
      }

      setState(() {
        performanceList = tempList;
        loading = false;
      });
    } catch (e) {
      debugPrint('Error loading performance data: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Performance Review'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: performanceList.length,
        itemBuilder: (context, index) {
          final item = performanceList[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 3,
            child: ListTile(
              title: Text(item['name']),
              subtitle: Text('Role: ${item['role']}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Reports: ${item['reports']}'),
                  Text('Shifts: ${item['shifts']}'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
