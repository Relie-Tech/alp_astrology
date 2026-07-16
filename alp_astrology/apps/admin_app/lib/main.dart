import 'package:flutter/material.dart';

import 'app.dart';
import 'services/admin_auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isAuthenticated = await AdminAuthService.isAuthenticated();
  runApp(AlpAdminApp(isAuthenticated: isAuthenticated));
}
