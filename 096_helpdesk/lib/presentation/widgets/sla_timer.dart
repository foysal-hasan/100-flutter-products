import 'dart:async';

import 'package:helpdesk/core/core.dart';

import '../../domain/report.dart';
import '../../domain/sla.dart';
import '../../domain/ticket.dart';
import '../desk.dart';
import 'tone.dart';

/// Live countdown to the ticket's resolution target.
class SlaTimer extends StatefulWidget {
  const SlaTimer(this.ticket, {super.key});

  final Ticket ticket;

  @override
  State<SlaTimer> createState() => _SlaTimerState();
}

class _SlaTimerState extends State<SlaTimer> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sla = Desk.watch(context).sla(widget.ticket);
    final style = SlaStyle.of(sla.state);
    final label = switch (sla.state) {
      SlaState.met || SlaState.missed => style.label,
      SlaState.paused => 'Paused',
      SlaState.breached => '${spanLabel(sla.left)} late',
      _ when sla.left.inHours >= 1 => spanLabel(sla.left),
      _ => Fmt.clock(sla.left),
    };
    return Semantics(
      label: 'SLA ${style.label}, $label',
      excludeSemantics: true,
      child: Pill(label, icon: style.icon, color: context.tone(style.color)),
    );
  }
}

class SlaStyle {
  const SlaStyle._(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;

  static SlaStyle of(SlaState state) => switch (state) {
    SlaState.onTrack => const SlaStyle._(
      'On track',
      Icons.timer_outlined,
      Color(0xFF15803D),
    ),
    SlaState.atRisk => const SlaStyle._(
      'At risk',
      Icons.timelapse_rounded,
      Color(0xFFB45309),
    ),
    SlaState.breached => const SlaStyle._(
      'Breached',
      Icons.timer_off_outlined,
      Color(0xFFDC2626),
    ),
    SlaState.paused => const SlaStyle._(
      'Paused',
      Icons.pause_circle_outline_rounded,
      Color(0xFF64748B),
    ),
    SlaState.met => const SlaStyle._(
      'In target',
      Icons.check_rounded,
      Color(0xFF15803D),
    ),
    SlaState.missed => const SlaStyle._(
      'Missed',
      Icons.close_rounded,
      Color(0xFFB45309),
    ),
  };
}
