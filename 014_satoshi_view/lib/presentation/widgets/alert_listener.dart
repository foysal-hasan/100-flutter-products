import 'dart:async';

import 'package:satoshi_view/core/core.dart';

import '../../domain/price_alert.dart';
import '../cubits/price_feed_cubit.dart';

/// Announces fired price alerts wherever the user is.
class AlertListener extends StatefulWidget {
  const AlertListener({super.key, required this.child});

  final Widget child;

  @override
  State<AlertListener> createState() => _AlertListenerState();
}

class _AlertListenerState extends State<AlertListener> {
  late final StreamSubscription<PriceAlert> _alerts;

  @override
  void initState() {
    super.initState();
    _alerts = context.read<PriceFeedCubit>().fired.listen((alert) {
      if (!mounted) return;
      context.toast(
        alert.kind == AlertKind.move
            ? '${alert.coinId} moved more than ${alert.target.toInt()}% today'
            : '${alert.coinId} reached ${Fmt.money(alert.target)}',
      );
    });
  }

  @override
  void dispose() {
    _alerts.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
