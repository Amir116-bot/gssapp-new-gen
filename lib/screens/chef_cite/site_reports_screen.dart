import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SiteReportsScreen extends StatefulWidget {
  const SiteReportsScreen({super.key});

  @override
  State<SiteReportsScreen> createState() => _SiteReportsScreenState();
}

class _SiteReportsScreenState extends State<SiteReportsScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _reportController = TextEditingController();

  String? _siteId;
  bool _loading = true;
  bool _submitting = false;
  String _message = '';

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

  Future<void> _submitReport() async {
    final text = _reportController.text.trim();
    if (text.isEmpty) {
      setState(() => _message = 'Please enter a report.');
      return;
    }

    if (_siteId == null) {
      setState(() => _message = 'No site assigned to your account.');
      return;
    }

    setState(() {
      _submitting = true;
      _message = '';
    });

    try {
      await _firestore.collection('site_reports').add({
        'site_id': _siteId,
        'chef_id': _auth.currentUser!.uid,
        'report_text': text,
        'created_at': FieldValue.serverTimestamp(),
      });

      _reportController.clear();
      setState(() => _message = 'Report submitted successfully.');
    } catch (e) {
      setState(() => _message = 'Failed to submit report: $e');
    } finally {
      setState(() => _submitting = false);
    }
  }

  Stream<QuerySnapshot> _getReportsStream() {
    if (_siteId == null) return const Stream.empty();

    return _firestore
        .collection('site_reports')
        .where('site_id', isEqualTo: _siteId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown';
    final dt = timestamp.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _reportController.dispose();
    super.dispose();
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
        appBar: AppBar(title: const Text('Site Reports')),
        body: const Center(child: Text('No site assigned to your account.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Site Reports'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _reportController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Write a new report',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton(
              onPressed: _submitting ? null : _submitReport,
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Submit Report'),
            ),
          ),
          if (_message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                _message,
                style: TextStyle(
                  color: _message.toLowerCase().contains('success') ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getReportsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error loading reports.'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No reports found.'));
                }
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final report = docs[index].data() as Map<String, dynamic>;
                    final text = report['report_text'] ?? '';
                    final timestamp = report['created_at'] as Timestamp?;
                    return ListTile(
                      title: Text(text),
                      subtitle: Text(_formatTimestamp(timestamp)),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
