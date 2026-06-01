import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgentReportScreen extends StatefulWidget {
  const AgentReportScreen({super.key});

  @override
  State<AgentReportScreen> createState() => _AgentReportScreenState();
}

class _AgentReportScreenState extends State<AgentReportScreen> {
  final TextEditingController _reportController = TextEditingController();
  bool _loading = false;
  String _message = '';

  Future<void> _submitReport() async {
    final user = FirebaseAuth.instance.currentUser;
    final reportText = _reportController.text.trim();

    if (reportText.isEmpty) {
      setState(() {
        _message = 'Please enter your report.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _message = '';
    });

    try {
      // حفظ التقرير داخل مجموعة "reports" في Firestore مع معرف المستخدم وتاريخ الإرسال
      await FirebaseFirestore.instance.collection('reports').add({
        'user_id': user?.uid,
        'report_text': reportText,
        'created_at': FieldValue.serverTimestamp(),
      });

      setState(() {
        _message = 'Report submitted successfully!';
      });

      _reportController.clear();
    } catch (e) {
      setState(() {
        _message = 'Failed to submit report. Please try again.';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _reportController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Issue'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _reportController,
              maxLines: 6,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Enter your daily report or issue',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _submitReport,
              child: const Text('Submit Report'),
            ),
            const SizedBox(height: 20),
            if (_message.isNotEmpty)
              Text(
                _message,
                style: TextStyle(
                  color: _message.toLowerCase().contains('success')
                      ? Colors.green
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
