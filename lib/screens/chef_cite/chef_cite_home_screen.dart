import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:gssapp/screens/chef_cite/groups_management_screen.dart';
import 'package:gssapp/screens/chef_cite/attendance_tracking_screen.dart';
import 'package:gssapp/screens/chef_cite/site_reports_screen.dart';
import 'package:gssapp/screens/chef_cite/inventory_management_screen.dart';
import 'package:gssapp/screens/chef_cite/communication_screen.dart';

class ChefCiteHomeScreen extends StatefulWidget {
  const ChefCiteHomeScreen({super.key});

  @override
  State<ChefCiteHomeScreen> createState() => _ChefCiteHomeScreenState();
}

class _ChefCiteHomeScreenState extends State<ChefCiteHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _chefName = '';
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadChefName();
  }

  Future<void> _loadChefName() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() {
          _chefName = 'Guest';
          _loading = false;
        });
        return;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _chefName = data['name'] ?? 'No Name';
          _loading = false;
        });
      } else {
        setState(() {
          _chefName = 'No Data';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _chefName = 'Erreur';
        _loading = false;
      });
    }
  }

  // مثال وظيفة لإرسال رسالة (يمكن إضافتها في شاشة الاتصال)
  Future<void> sendMessage(String message) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('communications').add({
      'senderId': user.uid,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FC), // خلفية ناعمة جداً
        extendBody: true, // لجعل شريط التنقل يطفو فوق الخلفية
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
            : Stack(
                children: [
                  // تدرج لوني علوي منحني بشكل عصري
                  Container(
                    height: 320,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF06B6D4)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        // شريط علوي أنيق
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.security, color: Colors.white, size: 24),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    'SecureGuard',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: const [
                                      Text(
                                        'Chef de cité',
                                        style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const CircleAvatar(
                                      radius: 20,
                                      backgroundColor: Color(0xFFE0F2FE),
                                      child: Icon(Icons.person, color: Color(0xFF1E3A8A)),
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),

                        // معلومات الحساب والحالة
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  FontAwesomeIcons.userShield,
                                  size: 55,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Bienvenue, $_chefName',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.greenAccent[400]?.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.greenAccent[400]!, width: 1.5),
                                ),
                                child: const Text(
                                  'Statut : Prêt',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        // شبكة العناصر (Grid Menu) الانسيابية
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: GridView.count(
                              physics: const BouncingScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 1.05,
                              children: [
                                _buildGridCard(
                                  icon: Icons.group_work_rounded,
                                  title: 'Groupes',
                                  subtitle: 'Gérer les agents',
                                  iconColor: const Color(0xFF0D9488),
                                  iconBgColor: const Color(0xFFCCFBF1),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupsManagementScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.map_rounded,
                                  title: 'Zones',
                                  subtitle: 'Définir la zone',
                                  iconColor: const Color(0xFF7C3AED),
                                  iconBgColor: const Color(0xFFEDE9FE),
                                  onTap: () {},
                                ),
                                _buildGridCard(
                                  icon: Icons.access_time_rounded,
                                  title: 'Présences',
                                  subtitle: 'Suivi des entrées',
                                  iconColor: const Color(0xFF2563EB),
                                  iconBgColor: const Color(0xFFDBEAFE),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceTrackingScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.report_rounded,
                                  title: 'Rapports',
                                  subtitle: 'Rapports de site',
                                  iconColor: const Color(0xFF475569),
                                  iconBgColor: const Color(0xFFF1F5F9),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SiteReportsScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.inventory_2_rounded,
                                  title: 'Stocks',
                                  subtitle: 'Gérer l\'inventaire',
                                  iconColor: const Color(0xFF059669),
                                  iconBgColor: const Color(0xFFD1FAE5),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryManagementScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.message_rounded,
                                  title: 'Messages',
                                  subtitle: 'Communications',
                                  iconColor: const Color(0xFFEA580C),
                                  iconBgColor: const Color(0xFFFFEDD5),
                                  badgeText: 'Nouv',
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunicationScreen())),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
        
        // شريط التنقل السفلي العائم (Floating Bottom Nav Bar)
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24),
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.blueGrey.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BottomNavigationBar(
                currentIndex: _selectedIndex,
                onTap: _onItemTapped,
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                selectedItemColor: const Color(0xFF2563EB),
                unselectedItemColor: Colors.blueGrey[300],
                showSelectedLabels: true,
                showUnselectedLabels: false, // إخفاء النصوص للعناصر غير المحددة
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Accueil'),
                  BottomNavigationBarItem(icon: Icon(Icons.folder_rounded), label: 'Rapports'),
                  BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Paramètres'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard({
    required IconData icon,
    required String title,
    String? subtitle,
    required Color iconColor,
    required Color iconBgColor,
    String? badgeText,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            spreadRadius: 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: iconColor.withOpacity(0.1),
          highlightColor: iconColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 32, color: iconColor),
                    ),
                    if (badgeText != null)
                      Positioned(
                        top: -2,
                        right: -10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Text(
                            badgeText,
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}