import 'dart:async';

import 'package:flutter/material.dart';

/// Rebuilds [builder] every minute (and on app resume) for live timing highlights.
class PanchangamClockBuilder extends StatefulWidget {
  const PanchangamClockBuilder({
    required this.builder,
    super.key,
  });

  final Widget Function(BuildContext context, DateTime tick) builder;

  @override
  State<PanchangamClockBuilder> createState() => _PanchangamClockBuilderState();
}

class _PanchangamClockBuilderState extends State<PanchangamClockBuilder>
    with WidgetsBindingObserver {
  Timer? _timer;
  late DateTime _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tick = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refreshTick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshTick();
    }
  }

  void _refreshTick() {
    if (!mounted) {
      return;
    }
    setState(() {
      _tick = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _tick);
  }
}
