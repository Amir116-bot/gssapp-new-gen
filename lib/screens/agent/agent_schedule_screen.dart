import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgentScheduleScreen extends StatelessWidget {
  const AgentScheduleScreen({super.key});

  Future<List<Map<String, dynamic>>> _fetchAgentSchedule() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in');

    final snapshot = await FirebaseFirestore.instance
        .collection('schedules')
        .where('agent_id', isEqualTo: user.uid)
        .orderBy('shift_date') // assuming it's stored in 'YYYY-MM-DD' format
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedule'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchAgentSchedule(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final schedules = snapshot.data!;
          if (schedules.isEmpty) {
            return const Center(child: Text('No schedule found.'));
          }

          return ListView.builder(
            itemCount: schedules.length,
            itemBuilder: (context, index) {
              final schedule = schedules[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text('Shift on ${schedule['shift_date']}'),
                  subtitle: Text('Time: ${schedule['shift_time']}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
