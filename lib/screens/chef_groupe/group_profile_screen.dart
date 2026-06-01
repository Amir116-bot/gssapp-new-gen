import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // لتحويل التاريخ لصيغة مقروءة

class GroupProfileScreen extends StatefulWidget {
  const GroupProfileScreen({super.key});

  @override
  State<GroupProfileScreen> createState() => _GroupProfileScreenState();
}

class _GroupProfileScreenState extends State<GroupProfileScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _groupNameController = TextEditingController();

  bool _loading = true;
  bool _saving = false;
  String? _groupId;
  DateTime? _createdAt;
  List<Map<String, dynamic>> _agents = [];

  Future<void> _loadGroupData() async {
    setState(() {
      _loading = true;
    });

    try {
      final userDoc = await _firestore.collection('users').doc(_auth.currentUser!.uid).get();
      _groupId = userDoc.data()?['group_id'];

      if (_groupId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No group assigned to this user.')),
        );
        return;
      }

      final groupDoc = await _firestore.collection('groups').doc(_groupId).get();

      if (groupDoc.exists) {
        final data = groupDoc.data()!;
        _groupNameController.text = data['group_name'] ?? '';
        final timestamp = data['created_at'] as Timestamp?;
        if (timestamp != null) {
          _createdAt = timestamp.toDate();
        }
      }

      // جلب أعضاء المجموعة (agents)
      final agentsQuery = await _firestore
          .collection('users')
          .where('group_id', isEqualTo: _groupId)
          .where('role', isEqualTo: 'agent')
          .get();

      _agents = agentsQuery.docs.map((doc) {
        final d = doc.data();
        return {
          'name': d['name'] ?? 'No Name',
          'email': d['email'] ?? '',
          'uid': d['uid'] ?? '',
        };
      }).toList();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load group data: $e')),
      );
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _saveGroupName() async {
    if (_groupNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group name cannot be empty.')),
      );
      return;
    }
    if (_groupId == null) return;

    setState(() {
      _saving = true;
    });

    try {
      await _firestore.collection('groups').doc(_groupId).update({
        'group_name': _groupNameController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Group name updated successfully.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update group name: $e')),
      );
    } finally {
      setState(() {
        _saving = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadGroupData();
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    return DateFormat.yMMMMd().format(date); // مثل: June 26, 2025
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _loadGroupData,
            tooltip: 'Reload Data',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // اسم المجموعة
            TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(
                labelText: 'Group Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.group),
              ),
            ),
            const SizedBox(height: 10),

            // تاريخ الإنشاء
            if (_createdAt != null)
              Text('Created at: ${_formatDate(_createdAt!)}',
                  style: const TextStyle(color: Colors.grey)),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saving ? null : _saveGroupName,
              child: _saving
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : const Text('Save Changes'),
            ),

            const SizedBox(height: 30),

            // قائمة أعضاء المجموعة (الموظفين)
            const Text(
              'Group Agents:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const Divider(),

            if (_agents.isEmpty)
              const Text('No agents found in this group.'),
            ..._agents.map((agent) => ListTile(
              leading: const Icon(Icons.person),
              title: Text(agent['name']),
              subtitle: Text(agent['email']),
            )),
          ],
        ),
      ),
    );
  }
}
