import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SchedulesManagementScreen extends StatefulWidget {
  const SchedulesManagementScreen({super.key});

  @override
  State<SchedulesManagementScreen> createState() => _SchedulesManagementScreenState();
}

class _SchedulesManagementScreenState extends State<SchedulesManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late String _groupId;

  final TextEditingController _agentIdController = TextEditingController();
  final TextEditingController _shiftDateController = TextEditingController();
  final TextEditingController _shiftTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGroupId();
  }

  Future<void> _loadGroupId() async {
    final userDoc = await _firestore.collection('users').doc(_auth.currentUser!.uid).get();
    setState(() {
      _groupId = userDoc.data()?['group_id'] ?? '';
    });
  }

  Future<void> _addSchedule() async {
    final agentId = _agentIdController.text.trim();
    final shiftDate = _shiftDateController.text.trim();
    final shiftTime = _shiftTimeController.text.trim();

    if (agentId.isEmpty || shiftDate.isEmpty || shiftTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    await _firestore.collection('schedules').add({
      'group_id': _groupId,
      'agent_id': agentId,
      'shift_date': shiftDate,
      'shift_time': shiftTime,
      'created_at': FieldValue.serverTimestamp(),
    });

    _agentIdController.clear();
    _shiftDateController.clear();
    _shiftTimeController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Schedule added successfully')),
    );
  }

  @override
  void dispose() {
    _agentIdController.dispose();
    _shiftDateController.dispose();
    _shiftTimeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_groupId.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Schedules'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Form to add new schedule
            TextField(
              controller: _agentIdController,
              decoration: const InputDecoration(
                labelText: 'Agent ID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _shiftDateController,
              decoration: const InputDecoration(
                labelText: 'Shift Date (YYYY-MM-DD)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _shiftTimeController,
              decoration: const InputDecoration(
                labelText: 'Shift Time (e.g., 08:00-16:00)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addSchedule,
              child: const Text('Add Schedule'),
            ),

            const SizedBox(height: 20),

            // Display list of schedules
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('schedules')
                    .where('group_id', isEqualTo: _groupId)
                    .orderBy('shift_date')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final schedules = snapshot.data!.docs;
                  if (schedules.isEmpty) {
                    return const Center(child: Text('No schedules found.'));
                  }
                  return ListView.builder(
                    itemCount: schedules.length,
                    itemBuilder: (context, index) {
                      final data = schedules[index].data()! as Map<String, dynamic>;
                      return ListTile(
                        title: Text('Agent ID: ${data['agent_id']}'),
                        subtitle: Text('${data['shift_date']} - ${data['shift_time']}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            schedules[index].reference.delete();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Schedule deleted')),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
