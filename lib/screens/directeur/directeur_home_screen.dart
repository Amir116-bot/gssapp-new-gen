import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'administrators_management_screen.dart';
import 'global_reports_screen.dart';
import 'company_budget_screen.dart';
import 'contracts_approval_screen.dart';
import 'directeur_profile_screen.dart';

class DirecteurHomeScreen extends StatefulWidget {
  const DirecteurHomeScreen({super.key});

  @override
  State<DirecteurHomeScreen> createState() => _DirecteurHomeScreenState();
}

class _DirecteurHomeScreenState extends State<DirecteurHomeScreen> {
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
        if (mounted) setState(() => _loading = false);
        return;
      }

      final doc = await _firestore.collection('users').doc(uid).get();
      if (mounted) {
        setState(() {
          _name = doc.data()?['name'] ?? 'Directeur';
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _name = 'Directeur';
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
        
        // يعرض المحتوى ديناميكياً بناءً على التبويب المختار في الأسفل
        body: _loading 
            ? const Center(child: CircularProgressIndicator()) 
            : _buildBodyContent(),
            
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
                selectedItemColor: const Color(0xFF1E3A8A),
                unselectedItemColor: Colors.blueGrey[300],
                showSelectedLabels: true,
                showUnselectedLabels: false,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Accueil'),
                  BottomNavigationBarItem(icon: Icon(Icons.supervised_user_circle_rounded), label: 'Admins'),
                  BottomNavigationBarItem(icon: Icon(Icons.analytics_rounded), label: 'Rapports'),
                  BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded), label: 'Budget'),
                  BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // دالة التحكم في عرض الصفحات من شريط التنقل السفلي
  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(); // الشاشة الرئيسية التي تحتوي على الشبكة (Grid)
      case 1:
        return const AdministratorsManagementScreen(); // صفحة إدارة المسؤولين
      case 2:
        return const GlobalReportsScreen(); // صفحة التقارير العامة
      case 3:
        return const CompanyBudgetScreen(); // صفحة الميزانية والخزنة
      case 4:
        return const DirecteurProfileScreen(); // صفحة الحساب الشخصي للمدير
      default:
        return _buildDashboard();
    }
  }

  // بناء واجهة لوحة التحكم (الشبكة والبطاقات الذكية)
  Widget _buildDashboard() {
    return Stack(
      children: [
        Container(
          height: 290,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF3B82F6)],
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
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'SecureGuard',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text(
                          'Directeur',
                          style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const CircleAvatar(
                            radius: 20,
                            backgroundColor: Color(0xFFDBEAFE),
                            child: Icon(Icons.person, color: Color(0xFF1E3A8A)),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Center(
                child: Column(
                  children: [
                    Text(
                      'Bienvenue, $_name',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Espace de Gestion Directeur',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: GridView.count(
                    physics: const BouncingScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                    children: [
                      _buildGridCard(
                        icon: Icons.supervised_user_circle_rounded,
                        title: 'Gestion Admins',
                        subtitle: 'Administrateurs',
                        iconColor: const Color(0xFF4F46E5),
                        iconBgColor: const Color(0xFFE0E7FF),
                        onTap: () {
                          // تفعيل الزر ونقله لشاشة إدارة المدراء بنجاح
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AdministratorsManagementScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.analytics_rounded,
                        title: 'Rapports Globaux',
                        subtitle: 'Voir les rapports',
                        iconColor: const Color(0xFF0D9488),
                        iconBgColor: const Color(0xFFCCFBF1),
                        onTap: () {
                          // تفعيل الزر ونقله لشاشة التقارير العامة بنجاح
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const GlobalReportsScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.account_balance_wallet_rounded,
                        title: 'Budget Entreprise',
                        subtitle: 'Finances & Solde',
                        iconColor: const Color(0xFF2563EB),
                        iconBgColor: const Color(0xFFDBEAFE),
                        onTap: () {
                          // شاشة الميزانية تعمل ومربوطة بشكل صحيح
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CompanyBudgetScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.gavel_rounded,
                        title: 'Approbation Contrats',
                        subtitle: 'Demandes en attente',
                        iconColor: const Color(0xFFEA580C),
                        iconBgColor: const Color(0xFFFFEDD5),
                        onTap: () {
                          // تفعيل الزر ونقله لشاشة الموافقة على العقود بنجاح
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ContractsApprovalScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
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
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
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
            padding: const EdgeInsets.all(14.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 30, color: iconColor),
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