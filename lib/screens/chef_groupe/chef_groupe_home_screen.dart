import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:gssapp/screens/chef_groupe/agents_management_screen.dart';
import 'package:gssapp/screens/chef_groupe/group_reports_screen.dart';
import 'package:gssapp/screens/chef_groupe/schedules_management_screen.dart';
import 'package:gssapp/screens/chef_groupe/communication_screen.dart';
import 'package:gssapp/screens/chef_groupe/group_profile_screen.dart';

class ChefGroupeHomeScreen extends StatefulWidget {
  const ChefGroupeHomeScreen({super.key});

  @override
  State<ChefGroupeHomeScreen> createState() => _ChefGroupeHomeScreenState();
}

class _ChefGroupeHomeScreenState extends State<ChefGroupeHomeScreen> {
  String? chefName;
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadChefName();
  }

  Future<void> _loadChefName() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() {
          chefName = 'Guest';
          isLoading = false;
        });
        return;
      }

      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (doc.exists) {
        setState(() {
          chefName = doc.data()?['name'] ?? 'Chef Groupe';
          isLoading = false;
        });
      } else {
        setState(() {
          chefName = 'Chef Groupe';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        chefName = 'Erreur';
        isLoading = false;
      });
    }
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
        backgroundColor: const Color(0xFFF4F7FC), // خلفية ناعمة ومريحة للعين
        extendBody: true, // لجعل القائمة السفلية تطفو بشكل شفاف فوق المحتوى
        body: isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF3B82F6)))
            : Stack(
                children: [
                  // الخلفية العلوية المتدرجة والمنحنية هندسياً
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
                        // الهيدر العلوي الأنيق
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
                                        'Chef de groupe',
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

                        // بطاقة الحالة و ترحيب المستخدم الشخصي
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
                                'Bienvenue, ${chefName ?? ''}',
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

                        // شبكة التحكم والوظائف الذكية (Grid View)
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
                                  icon: Icons.group_rounded,
                                  title: 'Agents',
                                  subtitle: 'Gérer les agents',
                                  iconColor: const Color(0xFF0D9488),
                                  iconBgColor: const Color(0xFFCCFBF1),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgentsManagementScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.assignment_rounded,
                                  title: 'Rapports',
                                  subtitle: 'Examiner les rapports',
                                  iconColor: const Color(0xFF2563EB),
                                  iconBgColor: const Color(0xFFDBEAFE),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupReportsScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.calendar_month_rounded,
                                  title: 'Plannings',
                                  subtitle: 'Gérer les horaires',
                                  iconColor: const Color(0xFF7C3AED),
                                  iconBgColor: const Color(0xFFEDE9FE),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SchedulesManagementScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.message_rounded,
                                  title: 'Messages',
                                  subtitle: 'Communication',
                                  iconColor: const Color(0xFFEA580C),
                                  iconBgColor: const Color(0xFFFFEDD5),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommunicationScreen())),
                                ),
                                _buildGridCard(
                                  icon: Icons.admin_panel_settings_rounded,
                                  title: 'Profil Groupe',
                                  subtitle: 'Détails du groupe',
                                  iconColor: const Color(0xFF059669),
                                  iconBgColor: const Color(0xFFD1FAE5),
                                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GroupProfileScreen())),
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

        // شريط التنقل السفلي العائم والمطور (Floating Bottom Navigation)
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
                showUnselectedLabels: false,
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

  // ويدجت بناء البطاقات بتأثير الـ Ripple الاحترافي والألوان المنسقة لكل أيقونة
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