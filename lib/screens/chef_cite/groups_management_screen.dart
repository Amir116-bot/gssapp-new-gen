import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GroupsManagementScreen extends StatefulWidget {
  const GroupsManagementScreen({super.key});

  @override
  State<GroupsManagementScreen> createState() => _GroupsManagementScreenState();
}

class _GroupsManagementScreenState extends State<GroupsManagementScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _siteId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSiteId();
  }

  Future<void> _loadSiteId() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _loading = false;
      });
      return;
    }

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    if (userDoc.exists) {
      setState(() {
        _siteId = userDoc.data()?['site_id'];
        _loading = false;
      });
    } else {
      setState(() {
        _siteId = null;
        _loading = false;
      });
    }
  }

  Future<void> _addGroup() async {
    if (_siteId == null) return;

    TextEditingController groupNameController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Group'),
        content: TextField(
          controller: groupNameController,
          decoration: const InputDecoration(
            labelText: 'Group Name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = groupNameController.text.trim();
              if (name.isNotEmpty) {
                await _firestore.collection('groups').add({
                  'site_id': _siteId,
                  'group_name': name,
                  'created_at': FieldValue.serverTimestamp(),
                  'chef_id': _auth.currentUser?.uid,
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_siteId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Groups Management')),
        body: const Center(
          child: Text('No site assigned to your account.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Groups Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Group',
            onPressed: _addGroup,
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('groups')
            .where('site_id', isEqualTo: _siteId)
            .orderBy('created_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading groups'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final groups = snapshot.data?.docs ?? [];

          if (groups.isEmpty) {
            return const Center(child: Text('No groups found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              final groupName = group['group_name'] ?? 'Unnamed Group';

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(groupName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Created: ${group['created_at'] != null ? (group['created_at'] as Timestamp).toDate().toLocal().toString().split('.')[0] : 'Unknown'}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      // تأكيد الحذف
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Confirm Delete'),
                          content: Text('Are you sure you want to delete "$groupName"?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        await _firestore.collection('groups').doc(group.id).delete();
                      }
                    },
                  ),
                  onTap: () {
                    // هنا يمكنك الانتقال لشاشة إدارة تفاصيل المجموعة، أو عرض أعضائها
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
