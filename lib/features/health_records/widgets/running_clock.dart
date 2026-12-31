import 'dart:async';

import 'package:flutter/widgets.dart';

/// Rebuilds what tells the time since something started, as the minutes pass.
class RunningClock extends StatefulWidget {
  const RunningClock({
    super.key,
    required this.isRunning,
    required this.builder,
    this.now = DateTime.now,
  });

  /// Whether time still counts; a clock that stands costs nothing.
  final bool isRunning;
  final Widget Function(BuildContext context, DateTime now) builder;
  final DateTime Function() now;

  @override
  State<RunningClock> createState() => _RunningClockState();
}

class _RunningClockState extends State<RunningClock> {
  /// Short enough that a minute never shows late by much.
  static const Duration _interval = Duration(seconds: 10);

  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(RunningClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  /// Runs only in view: off on a hidden tab and under a full-screen page.
  void _update() {
    final runs = widget.isRunning && TickerMode.valuesOf(context).enabled;
    if (runs == (_timer != null)) return;
    _timer?.cancel();
    _timer = runs ? Timer.periodic(_interval, (_) => setState(() {})) : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, widget.now());
}
