import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SalaryReviewScreen extends StatefulWidget {
  const SalaryReviewScreen({super.key});

  @override
  State<SalaryReviewScreen> createState() => _SalaryReviewScreenState();
}

class _SalaryReviewScreenState extends State<SalaryReviewScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateStatus(String docId, String newStatus) async {
    try {
      await _firestore.collection('salaries').doc(docId).update({
        'status': newStatus,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Salary marked as $newStatus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '';
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salary Review'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('salaries')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final salaries = snapshot.data!.docs;

          if (salaries.isEmpty) {
            return const Center(child: Text('No salary records found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: salaries.length,
            itemBuilder: (context, index) {
              final salary = salaries[index];
              final data = salary.data()! as Map<String, dynamic>;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(
                    '${data['user_name']} - ${data['month']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Amount: ${data['amount']} DZD'),
                      Text('Status: ${data['status']}'),
                      Text('Created at: ${_formatTimestamp(data['created_at'])}'),
                    ],
                  ),
                  trailing: data['status'] != 'Paid'
                      ? ElevatedButton(
                    onPressed: () => _updateStatus(salary.id, 'Paid'),
                    child: const Text('Mark Paid'),
                  )
                      : const Icon(Icons.check_circle, color: Colors.green),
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
