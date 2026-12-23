import 'dart:async';

import 'package:solemate/core/core.dart';

/// Ticks once a second until [until], then calls [onDone].
class Countdown extends StatefulWidget {
  const Countdown({
    super.key,
    required this.until,
    required this.builder,
    this.onDone,
  });

  final DateTime until;
  final Widget Function(BuildContext context, Duration left) builder;
  final VoidCallback? onDone;

  static String format(Duration left) {
    String two(int n) => n.toString().padLeft(2, '0');
    final clock =
        '${two(left.inHours % 24)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
    return left.inDays > 0 ? '${left.inDays}d $clock' : clock;
  }

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  late final Timer _timer;

  Duration get _left {
    final left = widget.until.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
      if (_left > Duration.zero) return;
      timer.cancel();
      widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
