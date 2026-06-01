import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InventoryManagementScreen extends StatefulWidget {
  const InventoryManagementScreen({super.key});

  @override
  State<InventoryManagementScreen> createState() => _InventoryManagementScreenState();
}

class _InventoryManagementScreenState extends State<InventoryManagementScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _siteId;
  bool _loading = true;

  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemQuantityController = TextEditingController();

  String _message = '';
  bool _submitting = false;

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

  Future<void> _addItem() async {
    final itemName = _itemNameController.text.trim();
    final itemQuantity = int.tryParse(_itemQuantityController.text.trim());

    if (itemName.isEmpty || itemQuantity == null || itemQuantity <= 0) {
      setState(() => _message = 'Please enter valid item name and quantity.');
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
      // Check if item already exists for this site
      final querySnapshot = await _firestore
          .collection('inventory')
          .where('site_id', isEqualTo: _siteId)
          .where('item_name', isEqualTo: itemName)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        // If item exists, update quantity
        final doc = querySnapshot.docs.first;
        final currentQty = doc['quantity'] ?? 0;
        await _firestore.collection('inventory').doc(doc.id).update({
          'quantity': currentQty + itemQuantity,
          'updated_at': FieldValue.serverTimestamp(),
        });
      } else {
        // Else, add new item
        await _firestore.collection('inventory').add({
          'site_id': _siteId,
          'item_name': itemName,
          'quantity': itemQuantity,
          'created_at': FieldValue.serverTimestamp(),
        });
      }

      _itemNameController.clear();
      _itemQuantityController.clear();

      setState(() => _message = 'Item added/updated successfully.');
    } catch (e) {
      setState(() => _message = 'Failed to add item: $e');
    } finally {
      setState(() => _submitting = false);
    }
  }

  Stream<QuerySnapshot> _getInventoryStream() {
    if (_siteId == null) return const Stream.empty();

    return _firestore
        .collection('inventory')
        .where('site_id', isEqualTo: _siteId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _itemQuantityController.dispose();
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
        appBar: AppBar(title: const Text('Inventory Management')),
        body: const Center(child: Text('No site assigned to your account.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Management'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Input for new inventory item
            TextField(
              controller: _itemNameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _itemQuantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _submitting ? null : _addItem,
              child: _submitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Add / Update Item'),
            ),
            if (_message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _message,
                  style: TextStyle(
                    color: _message.toLowerCase().contains('success') ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            const Divider(height: 30),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _getInventoryStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error loading inventory.'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Center(child: Text('No inventory items found.'));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final item = docs[index].data() as Map<String, dynamic>;
                      final name = item['item_name'] ?? 'Unnamed';
                      final qty = item['quantity'] ?? 0;
                      return ListTile(
                        title: Text(name),
                        trailing: Text('Qty: $qty'),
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
