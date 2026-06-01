import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'salary_review_screen.dart';
import 'financial_reports_screen.dart';
import 'financial_log_screen.dart';
import 'contracts_management_screen.dart';
import 'budget_overview_screen.dart';
import 'comptable_profile_screen.dart';

class ComptableHomeScreen extends StatefulWidget {
  const ComptableHomeScreen({super.key});

  @override
  State<ComptableHomeScreen> createState() => _ComptableHomeScreenState();
}

class _ComptableHomeScreenState extends State<ComptableHomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _username = '';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        final doc = await _firestore.collection('users').doc(uid).get();
        final data = doc.data();
        if (data != null && data.containsKey('name')) {
          setState(() {
            _username = data['name'];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching username: $e');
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
        extendBody: true, // للسماح للقائمة السفلية العائمة بالطفو بشكل متناسق
        body: Stack(
          children: [
            // الخلفية العلوية المتدرجة والمنحنية هندسياً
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
                                  _username.isNotEmpty ? _username : 'Comptable',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'Espace Comptable',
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

                  // أيقونة شارة الحسابات وحالة الاتصال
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
                            FontAwesomeIcons.userShield,
                            size: 55,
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

                  // شبكة الأدوات والمميزات المالية (Grid View)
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
                            icon: Icons.payments_rounded,
                            title: 'Révision des salaires',
                            subtitle: 'Approuver les salaires',
                            iconColor: const Color(0xFF0D9488),
                            iconBgColor: const Color(0xFFCCFBF1),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalaryReviewScreen())),
                          ),
                          _buildGridCard(
                            icon: Icons.insert_chart_rounded,
                            title: 'Rapports financiers',
                            subtitle: 'Examiner les rapports',
                            iconColor: const Color(0xFF2563EB),
                            iconBgColor: const Color(0xFFDBEAFE),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinancialReportsScreen())),
                          ),
                          _buildGridCard(
                            icon: Icons.receipt_long_rounded,
                            title: 'Journal financier',
                            subtitle: 'Suivre les transactions',
                            iconColor: const Color(0xFF475569),
                            iconBgColor: const Color(0xFFF1F5F9),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FinancialLogScreen())),
                          ),
                          _buildGridCard(
                            icon: Icons.assignment_rounded,
                            title: 'Gestion des contrats',
                            subtitle: 'Gérer les accords',
                            iconColor: const Color(0xFF059669),
                            iconBgColor: const Color(0xFFD1FAE5),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContractsManagementScreen())),
                          ),
                          _buildGridCard(
                            icon: Icons.pie_chart_rounded,
                            title: 'Aperçu du budget',
                            subtitle: 'Surveiller le budget',
                            iconColor: const Color(0xFFEA580C),
                            iconBgColor: const Color(0xFFFFFFEDD5),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetOverviewScreen())),
                          ),
                          _buildGridCard(
                            icon: Icons.person_rounded,
                            title: 'Mon profil',
                            subtitle: 'Gérer votre profil',
                            iconColor: const Color(0xFF4F46E5),
                            iconBgColor: const Color(0xFFEEF2FF),
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ComptableProfileScreen())),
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

        // شريط التنقل السفلي العائم (Floating Bottom Navigation)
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

  // ويدجت مخصصة لبناء بطاقات التحكم الفاخرة مع تأثير الـ Ripple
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
            spreadRadius: 0,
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
          highlightColor: iconColor.withOpacity(0.04),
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
                      child: Icon(icon, size: 30, color: iconColor),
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
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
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
                      fontSize: 11,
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