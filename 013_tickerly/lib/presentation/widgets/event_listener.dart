import 'dart:async';

import 'package:tickerly/core/core.dart';

import '../cubits/trading_cubit.dart';

/// Announces fills and price alerts wherever the user is.
class MarketEventListener extends StatefulWidget {
  const MarketEventListener({super.key, required this.child});

  final Widget child;

  @override
  State<MarketEventListener> createState() => _MarketEventListenerState();
}

class _MarketEventListenerState extends State<MarketEventListener> {
  late final StreamSubscription<String> _events;

  @override
  void initState() {
    super.initState();
    _events = context.read<TradingCubit>().events.listen((message) {
      if (mounted) context.toast(message);
    });
  }

  @override
  void dispose() {
    _events.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
