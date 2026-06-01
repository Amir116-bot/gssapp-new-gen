import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int totalRecords = 0;
  double totalPaid = 0;
  double totalPending = 0;

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    try {
      final snapshot = await _firestore.collection('salaries').get();

      double paidSum = 0;
      double pendingSum = 0;

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final amount = (data['amount'] ?? 0).toDouble();
        final status = data['status'] ?? 'Pending';

        if (status == 'Paid') {
          paidSum += amount;
        } else {
          pendingSum += amount;
        }
      }

      setState(() {
        totalRecords = snapshot.size;
        totalPaid = paidSum;
        totalPending = pendingSum;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      debugPrint('Error loading financial data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Reports'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildCard(
              icon: Icons.receipt_long,
              title: 'Total Records',
              value: totalRecords.toString(),
              color: Colors.blue,
            ),
            const SizedBox(height: 16),
            _buildCard(
              icon: Icons.check_circle,
              title: 'Total Paid',
              value: '${totalPaid.toStringAsFixed(2)} DA',
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            _buildCard(
              icon: Icons.pending_actions,
              title: 'Total Pending',
              value: '${totalPending.toStringAsFixed(2)} DA',
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 32, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
