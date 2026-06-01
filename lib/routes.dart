import 'package:flutter/material.dart';

import 'screens/agent/agent_home_screen.dart';
import 'screens/chef_groupe/chef_groupe_home_screen.dart';
import 'screens/chef_cite/chef_cite_home_screen.dart';
import 'screens/directeur/directeur_home_screen.dart';
import 'screens/directeur_regional/directeur_regional_home_screen.dart';
import 'screens/comptable/comptable_home_screen.dart';

import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/developer/developer_home_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  '/login': (context) => const LoginScreen(),
  '/signup': (context) => const SignUpScreen(),
  '/forgot-password': (context) => const ForgotPasswordScreen(),

  // Role-based routes
  '/agent': (context) => const AgentHomeScreen(),
  '/chef_groupe': (context) => const ChefGroupeHomeScreen(),
  '/chef_cite': (context) => const ChefCiteHomeScreen(),
  '/directeur': (context) => const DirecteurHomeScreen(),
  '/directeur_regional': (context) => const DirecteurRegionalHomeScreen(),
  '/comptable': (context) => const ComptableHomeScreen(),
  '/developer': (context) => const DeveloperHomeScreen(),
};
