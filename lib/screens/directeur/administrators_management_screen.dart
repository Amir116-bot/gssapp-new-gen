import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdministratorsManagementScreen extends StatelessWidget {
  const AdministratorsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrators Management'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('users')
            .where('role', whereIn: ['chef_cite', 'directeur_regional', 'comptable'])
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading administrators'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final admins = snapshot.data!.docs;

          if (admins.isEmpty) {
            return const Center(child: Text('No administrators found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: admins.length,
            itemBuilder: (context, index) {
              final data = admins[index].data() as Map<String, dynamic>;
              final docId = admins[index].id;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings, color: Colors.blue),
                  title: Text(data['name'] ?? 'No Name'),
                  subtitle: Text('${data['role']} | ${data['email']}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showEditDialog(context, firestore, docId, data);
                      } else if (value == 'notify') {
                        _showNotifyDialog(context, data['name'] ?? 'Administrator');
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [Icon(Icons.edit, size: 20), SizedBox(width: 8), Text('Edit')],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'notify',
                        child: Row(
                          children: [Icon(Icons.notifications, size: 20), SizedBox(width: 8), Text('Notify')],
                        ),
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

  void _showNotifyDialog(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Notification'),
        content: Text('Notification sent to $name (mock function).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, FirebaseFirestore firestore, String docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final emailController = TextEditingController(text: data['email']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Administrator'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
              enabled: false, // Optional: Prevent editing email
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await firestore.collection('users').doc(docId).update({
                'name': nameController.text.trim(),
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Administrator updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
