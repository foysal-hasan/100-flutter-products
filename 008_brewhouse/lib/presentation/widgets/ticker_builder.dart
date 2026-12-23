import 'dart:async';

import 'package:brewhouse/core/core.dart';

/// Rebuilds once per second while [enabled], for live order progress.
class TickerBuilder extends StatefulWidget {
  const TickerBuilder({
    super.key,
    required this.enabled,
    required this.builder,
  });

  final bool enabled;
  final WidgetBuilder builder;

  @override
  State<TickerBuilder> createState() => _TickerBuilderState();
}

class _TickerBuilderState extends State<TickerBuilder> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(TickerBuilder old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (!widget.enabled) {
      _timer?.cancel();
      _timer = null;
    } else {
      _timer ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
