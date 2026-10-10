import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';
import '../layout/alp_breakpoints.dart';
import 'alp_web_sidebar.dart';

class AlpPageShell extends StatelessWidget {
  const AlpPageShell({required this.child, super.key});
  
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AlpBreakpoints.largeTablet;

    if (!isDesktop) {
      return child;
    }

    return Scaffold(
      backgroundColor: AlpBrandColors.background,
      body: Row(
        children: [
          const AlpWebSidebar(),
          Expanded(child: child),
        ],
      ),
    );
  }
}
