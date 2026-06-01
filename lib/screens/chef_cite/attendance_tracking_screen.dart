import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AttendanceTrackingScreen extends StatefulWidget {
  const AttendanceTrackingScreen({super.key});

  @override
  State<AttendanceTrackingScreen> createState() => _AttendanceTrackingScreenState();
}

class _AttendanceTrackingScreenState extends State<AttendanceTrackingScreen> {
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

  Stream<QuerySnapshot> _getAttendanceStream() {
    if (_siteId == null) {
      return const Stream.empty();
    }

    // نفترض أن حضور الموظفين مخزن في مجموعة "attendance" مع وجود حقل site_id
    return _firestore
        .collection('attendance')
        .where('site_id', isEqualTo: _siteId)
        .orderBy('date', descending: true)
        .snapshots();
  }

  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown';
    final dt = timestamp.toDate();
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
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
        appBar: AppBar(title: const Text('Attendance Tracking')),
        body: const Center(child: Text('No site assigned to your account.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Tracking'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getAttendanceStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading attendance data.'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final attendanceDocs = snapshot.data?.docs ?? [];

          if (attendanceDocs.isEmpty) {
            return const Center(child: Text('No attendance records found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: attendanceDocs.length,
            itemBuilder: (context, index) {
              final attendance = attendanceDocs[index].data() as Map<String, dynamic>;
              final userId = attendance['user_id'] ?? 'Unknown';
              final checkIn = attendance['check_in'] as Timestamp?;
              final checkOut = attendance['check_out'] as Timestamp?;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text('User ID: $userId'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Check-in: ${_formatTimestamp(checkIn)}'),
                      Text('Check-out: ${_formatTimestamp(checkOut)}'),
                    ],
                  ),
                  // يمكنك إضافة زر أو أي عنصر تفاعلي هنا حسب الحاجة
                ),
              );
            },
          );
        },
      ),
    );
  }
}
