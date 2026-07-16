import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'services/admin_auth_service.dart';
import 'theme/admin_theme.dart';
import 'pages/generate_unlock_page.dart';

class AlpAdminApp extends StatefulWidget {
  const AlpAdminApp({super.key, required this.isAuthenticated});

  final bool isAuthenticated;

  @override
  State<AlpAdminApp> createState() => _AlpAdminAppState();
}

class _AlpAdminAppState extends State<AlpAdminApp> {
  late bool _isAuthenticated = widget.isAuthenticated;

  void _handleLoginSuccess() {
    setState(() => _isAuthenticated = true);
  }

  Future<void> _handleLogout() async {
    await AdminAuthService.logout();
    if (!mounted) {
      return;
    }
    setState(() => _isAuthenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ALP Admin',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.light(),
      home: _isAuthenticated
          ? GenerateUnlockPage(onLogout: _handleLogout)
          : LoginPage(onLoginSuccess: _handleLoginSuccess),
    );
  }
}
