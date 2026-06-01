import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class BudgetOverviewScreen extends StatefulWidget {
  const BudgetOverviewScreen({super.key});

  @override
  State<BudgetOverviewScreen> createState() => _BudgetOverviewScreenState();
}

class _BudgetOverviewScreenState extends State<BudgetOverviewScreen> {
  Future<Map<String, double>> _fetchBudgetData() async {
    final snapshot = await FirebaseFirestore.instance.collection('budget').get();

    double totalIncome = 0;
    double totalExpense = 0;

    for (var doc in snapshot.docs) {
      final data = doc.data();
      if (data['type'] == 'income') {
        totalIncome += (data['amount'] ?? 0).toDouble();
      } else if (data['type'] == 'expense') {
        totalExpense += (data['amount'] ?? 0).toDouble();
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }

  void _showAddBudgetDialog() {
    final _amountController = TextEditingController();
    final _descController = TextEditingController();
    String? _selectedType;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Budget Entry'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'income', child: Text('Income')),
                    DropdownMenuItem(value: 'expense', child: Text('Expense')),
                  ],
                  onChanged: (value) {
                    _selectedType = value;
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text('Add'),
              onPressed: () async {
                final amount = double.tryParse(_amountController.text.trim()) ?? 0;
                final description = _descController.text.trim();

                if (_selectedType != null && amount > 0 && description.isNotEmpty) {
                  await FirebaseFirestore.instance.collection('budget').add({
                    'type': _selectedType,
                    'amount': amount,
                    'description': description,
                    'created_at': FieldValue.serverTimestamp(),
                  });
                  Navigator.pop(context);
                  setState(() {}); // Refresh the UI
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.simpleCurrency(locale: 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Entry',
            onPressed: _showAddBudgetDialog,
          ),
        ],
      ),
      body: FutureBuilder<Map<String, double>>(
        future: _fetchBudgetData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final budget = snapshot.data!;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTile(
                  title: 'Total Income',
                  value: currency.format(budget['income']),
                  color: Colors.green,
                  icon: Icons.trending_up,
                ),
                const SizedBox(height: 16),
                _buildTile(
                  title: 'Total Expense',
                  value: currency.format(budget['expense']),
                  color: Colors.red,
                  icon: Icons.trending_down,
                ),
                const SizedBox(height: 16),
                _buildTile(
                  title: 'Balance',
                  value: currency.format(budget['balance']),
                  color: Colors.blue,
                  icon: Icons.account_balance_wallet,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTile({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value, style: TextStyle(fontSize: 18, color: color)),
      ),
    );
  }
}
