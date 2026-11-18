import 'package:flutter/material.dart';

import 'pages/generate_unlock_page.dart';
import 'pages/login_page.dart';
import 'services/admin_auth_service.dart';
import 'theme/admin_theme.dart';

class AlpAdminApp extends StatefulWidget {
  const AlpAdminApp({super.key, this.isAuthenticated});

  final bool? isAuthenticated;

  @override
  State<AlpAdminApp> createState() => _AlpAdminAppState();
}

class _AlpAdminAppState extends State<AlpAdminApp> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    if (widget.isAuthenticated != null) {
      _isAuthenticated = widget.isAuthenticated!;
      _isLoading = false;
    } else {
      _checkAuth();
    }
  }

  Future<void> _checkAuth() async {
    try {
      final authed = await AdminAuthService.isAuthenticated();
      if (mounted) {
        setState(() {
          _isAuthenticated = authed;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('AdminAuthService check failed: $e');
      if (mounted) {
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
      }
    }
  }

  void _handleLoginSuccess() {
    setState(() => _isAuthenticated = true);
  }

  Future<void> _handleLogout() async {
    try {
      await AdminAuthService.logout();
    } catch (e) {
      debugPrint('AdminAuthService logout failed: $e');
    }
    if (!mounted) {
      return;
    }
    setState(() => _isAuthenticated = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ALP Admin Suite',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.lightTheme(),
      darkTheme: AdminTheme.lightTheme(),
      themeMode: ThemeMode.light,
      home: _isLoading
          ? const Scaffold(
              backgroundColor: AdminTheme.background,
              body: Center(
                child: CircularProgressIndicator(
                  color: AdminTheme.gold,
                  strokeWidth: 2.5,
                ),
              ),
            )
          : (_isAuthenticated
              ? GenerateUnlockPage(onLogout: _handleLogout)
              : LoginPage(onLoginSuccess: _handleLoginSuccess)),
    );
  }
}
