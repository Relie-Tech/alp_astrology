import 'package:flutter/material.dart';

/// Butter-smooth animated tab content switcher.
///
/// Features:
/// - Subtle directional slide (slides gently in the direction of tab navigation).
/// - Silk-smooth fade transition so content does not snap abruptly.
/// - Cubic ease-out curve (`Curves.easeOutCubic`) for a natural, premium physics feel.
/// - Efficient: only the active tab is mounted and built.
class AlpSmoothTabSwitcher extends StatefulWidget {
  const AlpSmoothTabSwitcher({
    super.key,
    required this.currentIndex,
    required this.child,
    this.duration = const Duration(milliseconds: 260),
    this.slideDistance = 0.05,
  });

  /// The active tab index used to determine slide direction.
  final int currentIndex;

  /// The child widget representing the content of the active tab.
  final Widget child;

  /// Transition duration. Defaults to 260ms for a swift, silky glide.
  final Duration duration;

  /// Distance fraction of horizontal slide. Defaults to 0.05 (subtle 5%).
  final double slideDistance;

  @override
  State<AlpSmoothTabSwitcher> createState() => _AlpSmoothTabSwitcherState();
}

class _AlpSmoothTabSwitcherState extends State<AlpSmoothTabSwitcher> {
  int _previousIndex = 0;

  @override
  void didUpdateWidget(covariant AlpSmoothTabSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _previousIndex = oldWidget.currentIndex;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isForward = widget.currentIndex >= _previousIndex;
    final beginOffset = isForward
        ? Offset(widget.slideDistance, 0.0)
        : Offset(-widget.slideDistance, 0.0);

    return AnimatedSwitcher(
      duration: widget.duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          fit: StackFit.expand,
          alignment: Alignment.topLeft,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == ValueKey(widget.currentIndex);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: isIncoming ? beginOffset : -beginOffset,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey(widget.currentIndex),
        child: widget.child,
      ),
    );
  }
}
