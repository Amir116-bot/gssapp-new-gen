import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SummaryReportsScreen extends StatefulWidget {
  const SummaryReportsScreen({super.key});

  @override
  State<SummaryReportsScreen> createState() => _SummaryReportsScreenState();
}

class _SummaryReportsScreenState extends State<SummaryReportsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int totalAgents = 0;
  int totalReports = 0;
  int totalSites = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _fetchSummary();
  }

  Future<void> _fetchSummary() async {
    try {
      final agentsSnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'agent')
          .get();

      final reportsSnapshot = await _firestore.collection('reports').get();

      final sitesSnapshot = await _firestore.collection('sites').get();

      setState(() {
        totalAgents = agentsSnapshot.size;
        totalReports = reportsSnapshot.size;
        totalSites = sitesSnapshot.size;
        loading = false;
      });
    } catch (e) {
      debugPrint('Error fetching summary: $e');
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary Reports'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildSummaryCard('Total Agents', totalAgents, Icons.person),
            const SizedBox(height: 16),
            _buildSummaryCard('Total Reports', totalReports, Icons.assignment),
            const SizedBox(height: 16),
            _buildSummaryCard('Total Sites', totalSites, Icons.location_city),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, int count, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, size: 32, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: Text(
          count.toString(),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
