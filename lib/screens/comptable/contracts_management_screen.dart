import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ContractsManagementScreen extends StatefulWidget {
  const ContractsManagementScreen({super.key});

  @override
  State<ContractsManagementScreen> createState() => _ContractsManagementScreenState();
}

class _ContractsManagementScreenState extends State<ContractsManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Future<void> _showAddContractDialog() async {
    final _titleController = TextEditingController();
    final _partyController = TextEditingController();
    final _typeController = TextEditingController();
    String _status = 'Active';

    DateTime? startDate;
    DateTime? endDate;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Contract'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Contract Title'),
              ),
              TextField(
                controller: _partyController,
                decoration: const InputDecoration(labelText: 'Party Name'),
              ),
              TextField(
                controller: _typeController,
                decoration: const InputDecoration(labelText: 'Contract Type'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Start: '),
                  TextButton(
                    child: Text(startDate == null ? 'Select' : DateFormat('dd/MM/yyyy').format(startDate!)),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => startDate = picked);
                    },
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('End:   '),
                  TextButton(
                    child: Text(endDate == null ? 'Select' : DateFormat('dd/MM/yyyy').format(endDate!)),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 30)),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => endDate = picked);
                    },
                  ),
                ],
              ),
              DropdownButtonFormField<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'Expired', child: Text('Expired')),
                  DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                ],
                onChanged: (val) {
                  if (val != null) _status = val;
                },
                decoration: const InputDecoration(labelText: 'Status'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (_titleController.text.isEmpty || startDate == null || endDate == null) return;
              await _firestore.collection('contracts').add({
                'contract_title': _titleController.text,
                'party_name': _partyController.text,
                'contract_type': _typeController.text,
                'start_date': Timestamp.fromDate(startDate!),
                'end_date': Timestamp.fromDate(endDate!),
                'status': _status,
                'created_at': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contracts Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddContractDialog,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('contracts').orderBy('start_date', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final contracts = snapshot.data!.docs;

          if (contracts.isEmpty) {
            return const Center(child: Text('No contracts found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: contracts.length,
            itemBuilder: (context, index) {
              final data = contracts[index].data() as Map<String, dynamic>;

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.description, color: Colors.teal),
                  title: Text(data['contract_title'] ?? 'Untitled'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Party: ${data['party_name'] ?? 'N/A'}'),
                      Text('Type: ${data['contract_type'] ?? 'N/A'}'),
                      Text('From: ${_formatDate(data['start_date'])}'),
                      Text('To: ${_formatDate(data['end_date'])}'),
                      Text('Status: ${data['status'] ?? 'N/A'}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
