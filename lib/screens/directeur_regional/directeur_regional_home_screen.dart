import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'sites_overview_screen.dart';
import 'summary_reports_screen.dart';
import 'performance_review_screen.dart';
import 'approvals_screen.dart';
import 'directeur_regional_profile_screen.dart';

class DirecteurRegionalHomeScreen extends StatefulWidget {
  const DirecteurRegionalHomeScreen({super.key});

  @override
  State<DirecteurRegionalHomeScreen> createState() => _DirecteurRegionalHomeScreenState();
}

class _DirecteurRegionalHomeScreenState extends State<DirecteurRegionalHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _name = '';
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        if (mounted) setState(() => _loading = false); // حل مشكلة التعليق هنا
        return;
      }

      final doc = await _firestore.collection('users').doc(uid).get();
      if (mounted) {
        setState(() {
          _name = doc.data()?['name'] ?? 'Directeur Régional';
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      if (mounted) {
        setState(() {
          _name = 'Directeur Régional';
          _loading = false;
        });
      }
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
        backgroundColor: const Color(0xFFF4F7FC),
        extendBody: true,
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)))
            : _buildBodyContent(), // تفعيل التغيير الديناميكي للمحتوى بناءً على التبويب المختار

        bottomNavigationBar: _loading
            ? null
            : Padding(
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

  // دالة لتحديد أي شاشة تعرض بناءً على التبويب السفلي المختار
  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(); // عرض الشاشة الرئيسية وأدواتها
      case 1:
        return const SummaryReportsScreen(); // عرض شاشة التقارير والملخصات الإقليمية
      case 2:
        return const DirecteurRegionalProfileScreen(); // عرض ملف البروفايل الخاص بالمدير الإقليمي
      default:
        return _buildDashboard();
    }
  }

  // تجميع واجهة لوحة التحكم هنا لسهولة التبديل
  Widget _buildDashboard() {
    return Stack(
      children: [
        Container(
          height: 320,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF2563EB)],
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
                            color: Colors.white.withOpacity(0.15),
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
                          children: [
                            Text(
                              _name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Dir. Régional',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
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
                            backgroundColor: Color(0xFFEFF6FF),
                            child: Icon(Icons.person, color: Color(0xFF1E3A8A)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        FontAwesomeIcons.mapLocationDot,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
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
              const SizedBox(height: 24),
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
                        icon: Icons.map_rounded,
                        title: 'Carte zones',
                        subtitle: 'Zones de la région',
                        iconColor: const Color(0xFF7C3AED),
                        iconBgColor: const Color(0xFFEDE9FE),
                        onTap: () {},
                      ),
                      _buildGridCard(
                        icon: Icons.directions_walk_rounded,
                        title: 'Mouvements',
                        subtitle: 'Localisation/horaires',
                        iconColor: const Color(0xFFEA580C),
                        iconBgColor: const Color(0xFFFFEDD5),
                        onTap: () {},
                      ),
                      _buildGridCard(
                        icon: Icons.access_time_rounded,
                        title: 'Horaires',
                        subtitle: 'Définir les plages',
                        iconColor: const Color(0xFF4F46E5),
                        iconBgColor: const Color(0xFFE0E7FF),
                        onTap: () {},
                      ),
                      _buildGridCard(
                        icon: Icons.apartment_rounded,
                        title: 'Sites',
                        subtitle: 'Gérer les sites',
                        iconColor: const Color(0xFF0D9488),
                        iconBgColor: const Color(0xFFCCFBF1),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SitesOverviewScreen())),
                      ),
                      _buildGridCard(
                        icon: Icons.insert_chart_rounded,
                        title: 'Synthèse',
                        subtitle: 'Rapports كonsolidés',
                        iconColor: const Color(0xFF2563EB),
                        iconBgColor: const Color(0xFFDBEAFE),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SummaryReportsScreen())),
                      ),
                      _buildGridCard(
                        icon: Icons.grade_rounded,
                        title: 'Évaluation',
                        subtitle: 'Perf. site & agent',
                        iconColor: const Color(0xFF475569),
                        iconBgColor: const Color(0xFFF1F5F9),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PerformanceReviewScreen())),
                      ),
                      _buildGridCard(
                        icon: Icons.check_circle_rounded,
                        title: 'Approbations',
                        subtitle: 'Gérer les demandes',
                        iconColor: const Color(0xFF059669),
                        iconBgColor: const Color(0xFFD1FAE5),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ApprovalsScreen())),
                      ),
                      _buildGridCard(
                        icon: Icons.person_rounded,
                        title: 'Mon profil',
                        subtitle: 'Paramètres du compte',
                        iconColor: const Color(0xFFD97706),
                        iconBgColor: const Color(0xFFFEF3C7),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DirecteurRegionalProfileScreen())),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 80), // ترك مساحة فارغة حتى لا يغطي شريط التنقل على العناصر
            ],
          ),
        ),
      ],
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
            color: Colors.black.withOpacity(0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          splashColor: iconColor.withOpacity(0.08),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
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
                      child: Icon(icon, size: 28, color: iconColor),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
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