import 'package:helpdesk/core/core.dart';

import 'people.dart';
import 'sla.dart';
import 'ticket.dart';

enum AlertKind {
  breach('SLA breached', Icons.timer_off_outlined, Color(0xFFDC2626)),
  risk('Deadline close', Icons.timer_outlined, Color(0xFFB45309)),
  reply('Customer replied', Icons.reply_rounded, Color(0xFF0284C7)),
  unassigned('Needs an owner', Icons.person_search_outlined, Color(0xFF7C3AED)),
  lowRating('Low rating', Icons.sentiment_dissatisfied, Color(0xFFEA580C));

  const AlertKind(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class DeskAlert extends Equatable {
  const DeskAlert(this.kind, this.ticket, this.at);

  final AlertKind kind;
  final Ticket ticket;
  final DateTime at;

  /// A new customer message makes a fresh alert of the same kind.
  String get id =>
      '${kind.name}-${ticket.id}'
      '${kind == AlertKind.reply ? '-${at.millisecondsSinceEpoch}' : ''}';

  @override
  List<Object?> get props => [id];
}

/// What [meId] should look at, newest first: their own deadlines and replies,
/// urgent tickets nobody owns, and poor ratings.
List<DeskAlert> deskAlerts(
  List<Ticket> tickets,
  List<SlaPolicy> policies,
  DateTime now,
) {
  final alerts = <DeskAlert>[];
  for (final t in tickets.where((t) => !t.isMerged)) {
    final mine = t.assigneeId == meId;
    final state = SlaStatus(t, SlaPolicy.of(t.priority, policies), now).state;
    if (mine && state == SlaState.breached) {
      alerts.add(DeskAlert(AlertKind.breach, t, t.updatedAt));
    }
    if (mine && state == SlaState.atRisk) {
      alerts.add(DeskAlert(AlertKind.risk, t, t.updatedAt));
    }
    if (mine && t.awaitsReply && t.messages.length > 1) {
      alerts.add(DeskAlert(AlertKind.reply, t, t.messages.last.sentAt));
    }
    if (!t.isSolved && t.isUnassigned && t.priority.index <= 1) {
      alerts.add(DeskAlert(AlertKind.unassigned, t, t.createdAt));
    }
    if (mine && (t.rating ?? 5) <= 2) {
      alerts.add(DeskAlert(AlertKind.lowRating, t, t.updatedAt));
    }
  }
  return alerts..sort((a, b) => b.at.compareTo(a.at));
}
