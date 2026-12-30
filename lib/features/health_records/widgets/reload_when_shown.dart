import 'dart:async';

import 'package:flutter/widgets.dart';

/// Reloads a health screen every time it comes into view: when it opens, when
/// its tab or the page above it is left for it, and when the app returns to
/// the foreground. The values change without the phone knowing, on the server
/// and on the web.
mixin ReloadWhenShown<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _lifecycle;
  bool _isShown = false;

  /// Whether the screen is in view.
  bool get isShown => _isShown;

  /// Reads what the screen shows again. Must not throw.
  Future<void> reload();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _reloadIfShown);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Off on a hidden tab and under a full-screen page.
    final isShown = TickerMode.valuesOf(context).enabled;
    if (isShown == _isShown) return;
    _isShown = isShown;
    // After the frame, since the load tells its listeners at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => _reloadIfShown());
  }

  void _reloadIfShown() {
    if (mounted && _isShown) unawaited(reload());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
