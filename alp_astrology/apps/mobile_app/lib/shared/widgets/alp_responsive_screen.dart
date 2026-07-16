import 'package:flutter/material.dart';

import '../layout/alp_responsive.dart';

/// Safe-area wrapper with optional centred max-width content on tablets.
class AlpResponsiveScreen extends StatelessWidget {
  const AlpResponsiveScreen({
    required this.child,
    this.top = true,
    this.bottom = true,
    this.left = true,
    this.right = true,
    this.constrainWidth = true,
    super.key,
  });

  final Widget child;
  final bool top;
  final bool bottom;
  final bool left;
  final bool right;
  final bool constrainWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (!constrainWidth) {
            return child;
          }

          final maxWidth = AlpResponsive.contentMaxWidth(context);
          if (constraints.maxWidth <= maxWidth) {
            return child;
          }

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

/// Scrollable page shell with responsive padding and safe area.
class AlpResponsiveScrollView extends StatelessWidget {
  const AlpResponsiveScrollView({
    required this.children,
    this.top = true,
    this.bottom = true,
    this.padding,
    super.key,
  });

  final List<Widget> children;
  final bool top;
  final bool bottom;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return AlpResponsiveScreen(
      top: top,
      bottom: bottom,
      child: ListView(
        padding: padding ?? AlpResponsive.pagePadding(context),
        children: children,
      ),
    );
  }
}

/// Text that avoids overflow on narrow screens.
class AlpResponsiveText extends StatelessWidget {
  const AlpResponsiveText(
    this.text, {
    required this.style,
    this.maxLines = 1,
    this.textAlign,
    this.fitWhenTight = false,
    super.key,
  });

  final String text;
  final TextStyle? style;
  final int maxLines;
  final TextAlign? textAlign;
  final bool fitWhenTight;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
    );

    if (!fitWhenTight) {
      return textWidget;
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: style,
        maxLines: maxLines,
        textAlign: textAlign,
      ),
    );
  }
}
