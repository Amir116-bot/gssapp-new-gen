import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../routes.dart'; // الوصول إلى مسارات لوحة التحكم الإدارية
import 'agent_schedule_screen.dart';      // استيراد شاشة الجدول
import 'agent_notifications_screen.dart'; // استيراد شاشة الإشعارات
import 'agent_report_screen.dart';        // استيراد شاشة تقديم التقارير
import 'agent_profile_screen.dart';       // استيراد شاشة الملف الشخصي

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({super.key});

  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
  int _selectedIndex = 0;
  String userName = "رقيب أحمد";

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showAdminMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'Panneau d\'administration',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                ),
                const SizedBox(height: 20),
                ListView(
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  children: appRoutes.keys.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        tileColor: Colors.blue[50],
                        leading: const Icon(Icons.security, color: Color(0xFF3B82F6)),
                        title: Text(
                          route,
                          style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                          textDirection: TextDirection.ltr,
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.blueGrey),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, route);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7FC),
        extendBody: true,
        
        // تفعيل التحكم بمحتوى الصفحة بناءً على العنصر المختار من شريط التنقل السفلي
        body: _buildBodyContent(),
        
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
                  BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Patrouilles'),
                  BottomNavigationBarItem(icon: Icon(Icons.folder_rounded), label: 'Rapports'),
                  BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Stats'),
                  BottomNavigationBarItem(icon: Icon(Icons.settings_rounded), label: 'Paramètres'),
                ],
              ),
            ),
          ),
        ),
        
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 90.0),
          child: FloatingActionButton(
            onPressed: _showAdminMenu,
            elevation: 4,
            backgroundColor: const Color(0xFFF59E0B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 28),
          ),
        ),
      ),
    );
  }

  // دالة لتحديد المحتوى المعروض بناءً على التبويب المختار بالأسفل
  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard(); // شاشة العرض الرئيسية للأجهزة والبطاقات
      case 1:
        return _buildPlaceholderScreen('Écran des Patrouilles'); // صفحة الدوريات (تستبدل بملفها إن وجد)
      case 2:
        return const AgentReportScreen(); // شاشة التقارير الخاصة بالعميل عند الضغط على التبويب السفلي
      case 3:
        return _buildPlaceholderScreen('Écran des Statistiques'); // صفحة الإحصائيات (تستبدل بملفها إن وجد)
      case 4:
        return const AgentProfileScreen(); // شاشة بروفايل العميل من شريط التنقل السفلي
      default:
        return _buildDashboard();
    }
  }

  // تجميع لوحة التحكم الرئيسية والبطاقات في دالة منفصلة
  Widget _buildDashboard() {
    return Stack(
      children: [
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
                              'Agent',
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
                            radius: 22,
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
                      'Bienvenue, $userName',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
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
              const SizedBox(height: 35),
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
                        icon: Icons.calendar_month_rounded,
                        title: 'Mon planning',
                        subtitle: 'Quarts assignés',
                        iconColor: const Color(0xFF0D9488),
                        iconBgColor: const Color(0xFFCCFBF1),
                        onTap: () {
                          // تفعيل النقل لشاشة الجدول الزمني للعميل
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AgentScheduleScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.notifications_rounded,
                        title: 'Notifications',
                        subtitle: 'Alertes récentes',
                        iconColor: const Color(0xFF2563EB),
                        iconBgColor: const Color(0xFFDBEAFE),
                        badgeText: '3',
                        onTap: () {
                          // تفعيل النقل لشاشة الإشعارات للعميل
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AgentNotificationsScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.report_problem_rounded,
                        title: 'Signaler',
                        subtitle: 'Soumettre un rapport',
                        iconColor: const Color(0xFFEA580C),
                        iconBgColor: const Color(0xFFFFEDD5),
                        onTap: () {
                          // تفعيل النقل لشاشة تقديم التقارير والمشاكل للعميل
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AgentReportScreen()),
                          );
                        },
                      ),
                      _buildGridCard(
                        icon: Icons.person_rounded,
                        title: 'Mon profil',
                        subtitle: 'Gérer vos infos',
                        iconColor: const Color(0xFF4F46E5),
                        iconBgColor: const Color(0xFFE0E7FF),
                        onTap: () {
                          // تفعيل النقل لشاشة تعديل الملف الشخصي وحساب العميل
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const AgentProfileScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 80), // لمنع تغطية شريط التنقل على محتويات الصفحة السفلى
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
                        right: -5,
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

  // شاشة مؤقتة للتبويبات التي لا تملك ملفات مخصصة حالياً من شريط التنقل السفلي
  Widget _buildPlaceholderScreen(String title) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          '$title Contenu',
          style: const TextStyle(fontSize: 18, color: Colors.blueGrey),
        ),
      ),
    );
  }
}