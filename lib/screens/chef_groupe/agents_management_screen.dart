import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgentsManagementScreen extends StatefulWidget {
  const AgentsManagementScreen({super.key});

  @override
  State<AgentsManagementScreen> createState() => _AgentsManagementScreenState();
}

class _AgentsManagementScreenState extends State<AgentsManagementScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late String _groupId;
  final TextEditingController _emailController = TextEditingController();
  bool _loading = false;
  String _message = '';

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

  Future<void> _addAgentToGroup() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _message = 'Please enter an email.');
      return;
    }
    setState(() {
      _loading = true;
      _message = '';
    });

    try {
      // ابحث عن المستخدم حسب البريد الإلكتروني
      final querySnapshot = await _firestore.collection('users').where('email', isEqualTo: email).get();

      if (querySnapshot.docs.isEmpty) {
        setState(() {
          _message = 'No user found with this email.';
          _loading = false;
        });
        return;
      }

      final agentDoc = querySnapshot.docs.first;

      // تحقق إذا كان المستخدم بالفعل ضمن مجموعة أخرى
      if (agentDoc.data()['group_id'] != null && agentDoc.data()['group_id'] != '') {
        setState(() {
          _message = 'User already belongs to a group.';
          _loading = false;
        });
        return;
      }

      // تحديث المستخدم لربطه بالمجموعة الحالية
      await _firestore.collection('users').doc(agentDoc.id).update({
        'group_id': _groupId,
      });

      setState(() {
        _message = 'Agent added to group successfully.';
        _emailController.clear();
      });
    } catch (e) {
      setState(() {
        _message = 'Failed to add agent: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _removeAgent(String agentId) async {
    try {
      await _firestore.collection('users').doc(agentId).update({
        'group_id': '',
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agent removed from group')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove agent: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_groupId == null || _groupId.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Agents'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // إضافة موظف جديد عبر البريد الإلكتروني
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Agent Email',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loading ? null : _addAgentToGroup,
                  child: _loading ? const CircularProgressIndicator() : const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message.contains('success') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 16),

            // قائمة الموظفين المرتبطين بالمجموعة
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .where('group_id', isEqualTo: _groupId)
                    .where('role', isEqualTo: 'agent')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final agents = snapshot.data!.docs;

                  if (agents.isEmpty) {
                    return const Center(child: Text('No agents in this group.'));
                  }

                  return ListView.builder(
                    itemCount: agents.length,
                    itemBuilder: (context, index) {
                      final agent = agents[index];
                      final agentData = agent.data() as Map<String, dynamic>;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(agentData['name'] ?? 'No name'),
                          subtitle: Text(agentData['email'] ?? ''),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeAgent(agent.id),
                          ),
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
