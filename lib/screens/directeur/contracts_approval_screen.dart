import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ContractsApprovalScreen extends StatefulWidget {
  const ContractsApprovalScreen({super.key});

  @override
  State<ContractsApprovalScreen> createState() => _ContractsApprovalScreenState();
}

class _ContractsApprovalScreenState extends State<ContractsApprovalScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateStatus(String contractId, String status) async {
    try {
      await _firestore.collection('contracts').doc(contractId).update({
        'status': status,
        'approved_at': Timestamp.now(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Contract $status successfully.')),
      );
    } catch (e) {
      debugPrint('Error updating contract status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contracts Approval'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('contracts')
            .where('status', isEqualTo: 'Pending')
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final contracts = snapshot.data!.docs;

          if (contracts.isEmpty) {
            return const Center(child: Text('No pending contracts.'));
          }

          return ListView.builder(
            itemCount: contracts.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final contract = contracts[index];
              final data = contract.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                child: ListTile(
                  title: Text(data['title'] ?? 'No Title'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['description'] ?? 'No Description'),
                      const SizedBox(height: 8),
                      Text(
                        'Proposed by: ${data['proposed_by_name'] ?? 'Unknown'}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Amount: ${data['amount'] ?? 'N/A'} DZD',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _updateStatus(contract.id, 'Approved'),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _updateStatus(contract.id, 'Rejected'),
                      ),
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
