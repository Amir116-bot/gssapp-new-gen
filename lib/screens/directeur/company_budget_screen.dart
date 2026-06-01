import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CompanyBudgetScreen extends StatefulWidget {
  const CompanyBudgetScreen({super.key});

  @override
  State<CompanyBudgetScreen> createState() => _CompanyBudgetScreenState();
}

class _CompanyBudgetScreenState extends State<CompanyBudgetScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  double totalBudget = 0;
  double totalExpenses = 0;
  double currentBalance = 0;
  String? note;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchBudget();
  }

  Future<void> _fetchBudget() async {
    try {
      final doc = await _firestore.collection('company_data').doc('budget').get();
      final data = doc.data();

      setState(() {
        totalBudget = (data?['total_budget'] ?? 0).toDouble();
        totalExpenses = (data?['total_expenses'] ?? 0).toDouble();
        currentBalance = totalBudget - totalExpenses;
        note = data?['note'] ?? '';
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
      });
      debugPrint('Error fetching budget: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Budget Overview'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildBudgetCard('Total Budget', totalBudget, Icons.account_balance_wallet),
            const SizedBox(height: 16),
            _buildBudgetCard('Total Expenses', totalExpenses, Icons.money_off),
            const SizedBox(height: 16),
            _buildBudgetCard('Current Balance', currentBalance, Icons.account_balance),
            const SizedBox(height: 24),
            if (note != null && note!.isNotEmpty)
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Finance Note:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                      ),
                      const SizedBox(height: 8),
                      Text(note!, style: const TextStyle(fontSize: 14)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetCard(String title, double amount, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 32, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          '${amount.toStringAsFixed(2)} DZD',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
