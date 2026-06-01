import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SitesOverviewScreen extends StatefulWidget {
  const SitesOverviewScreen({super.key});

  @override
  State<SitesOverviewScreen> createState() => _SitesOverviewScreenState();
}

class _SitesOverviewScreenState extends State<SitesOverviewScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  late Future<List<DocumentSnapshot>> _sitesFuture;

  @override
  void initState() {
    super.initState();
    _sitesFuture = _loadSites();
  }

  Future<List<DocumentSnapshot>> _loadSites() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return [];

    // Optional: if each site has a `region_director_id` to match
    final querySnapshot = await _firestore
        .collection('sites')
        .where('region_director_id', isEqualTo: currentUser.uid)
        .get();

    return querySnapshot.docs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sites Overview'),
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _sitesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading sites: ${snapshot.error}'));
          }

          final sites = snapshot.data ?? [];

          if (sites.isEmpty) {
            return const Center(child: Text('No sites found for your region.'));
          }

          return ListView.builder(
            itemCount: sites.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final site = sites[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(site['site_name'] ?? 'Unnamed Site'),
                  subtitle: Text('Chef ID: ${site['chef_id'] ?? 'N/A'}'),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    // Optional: navigate to detailed site info screen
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
