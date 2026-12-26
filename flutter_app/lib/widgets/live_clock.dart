import 'dart:async';

import 'package:flutter/widgets.dart';

/// Rebuilds [builder] often enough for a countdown shown in whole minutes, and
/// at once when the app comes back to the front.
class LiveClock extends StatefulWidget {
  final WidgetBuilder builder;

  const LiveClock({super.key, required this.builder});

  @override
  State<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends State<LiveClock> {
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(() {});
    });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
