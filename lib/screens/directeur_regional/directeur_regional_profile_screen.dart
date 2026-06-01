import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gssapp/screens/auth/login_screen.dart';

class DirecteurRegionalProfileScreen extends StatefulWidget {
  const DirecteurRegionalProfileScreen({super.key});

  @override
  State<DirecteurRegionalProfileScreen> createState() =>
      _DirecteurRegionalProfileScreenState();
}

class _DirecteurRegionalProfileScreenState
    extends State<DirecteurRegionalProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _nameController = TextEditingController();
  User? _user;
  String _email = '';
  String _role = 'directeur_regional';
  bool _loading = true;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    try {
      _user = _auth.currentUser;
      if (_user != null) {
        final uid = _user!.uid;
        final doc = await _firestore.collection('users').doc(uid).get();
        
        if (doc.exists) {
          final data = doc.data();
          setState(() {
            _email = _user!.email ?? '';
            _nameController.text = data?['name'] ?? '';
            _role = data?['role'] ?? 'directeur_regional';
          });
        } else {
          setState(() {
            _message = 'مستند المستخدم غير موجود في قاعدة البيانات';
          });
        }
      }
    } catch (e) {
      setState(() {
        _message = 'فشل في تحميل بيانات الملف الشخصي: $e';
      });
    } finally {
      // نضمن إيقاف مؤشر التحميل هنا في كل الحالات
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _updateName() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) return;

    try {
      await _user!.updateDisplayName(newName);
      await _firestore
          .collection('users')
          .doc(_user!.uid)
          .update({'name': newName});
      setState(() => _message = 'Name updated successfully.');
    } catch (e) {
      setState(() => _message = 'Failed to update name.');
    }
  }

  Future<void> _changePassword() async {
    try {
      await _auth.sendPasswordResetEmail(email: _email);
      setState(() => _message = 'Password reset email sent.');
    } catch (e) {
      setState(() => _message = 'Failed to send reset email.');
    }
  }

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(Icons.email),
                border: const OutlineInputBorder(),
                hintText: _email,
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              enabled: false,
              decoration: InputDecoration(
                labelText: 'Role',
                prefixIcon: const Icon(Icons.security),
                border: const OutlineInputBorder(),
                hintText: _role,
              ),
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _updateName,
              icon: const Icon(Icons.save),
              label: const Text('Update Name'),
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: _changePassword,
              icon: const Icon(Icons.lock_reset),
              label: const Text('Reset Password'),
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
            const SizedBox(height: 20),

            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message.contains('success') || _message.contains('sent')
                      ? Colors.green
                      : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
