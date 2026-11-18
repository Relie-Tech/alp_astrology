import 'package:flutter/material.dart';

import '../../theme/alp_brand_colors.dart';
import '../layout/alp_breakpoints.dart';
import 'alp_web_sidebar.dart';

class AlpPageShell extends StatefulWidget {
  const AlpPageShell({required this.child, super.key});
  
  final Widget child;

  @override
  State<AlpPageShell> createState() => _AlpPageShellState();
}

class _AlpPageShellState extends State<AlpPageShell> {
  bool _isCollapsed = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = AlpBreakpoints.showDesktopSidebar(width);

    if (!isDesktop) {
      return widget.child;
    }

    if (_isCollapsed) {
      return Scaffold(
        backgroundColor: AlpBrandColors.background,
        body: Stack(
          children: [
            widget.child,
            Positioned(
              top: 14,
              left: 14,
              child: Material(
                elevation: 4,
                color: Colors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: 'Menu / மெனுவைக் காட்டு',
                  icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E1B4B), size: 20),
                  onPressed: () => setState(() => _isCollapsed = false),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AlpBrandColors.background,
      body: Row(
        children: [
          AlpWebSidebar(
            onToggleCollapse: () => setState(() => _isCollapsed = true),
          ),
          Expanded(child: widget.child),
        ],
      ),
    );
  }
}
