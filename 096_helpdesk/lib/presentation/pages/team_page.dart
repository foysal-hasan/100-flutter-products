import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/report.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import 'agent_page.dart';

class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  /// Gives every free ticket to the best agent, one at a time so load counts
  /// stay right.
  void _distribute(BuildContext context) {
    final desk = Desk.read(context);
    final now = DateTime.now();
    var all = desk.tickets;
    final before = <Ticket>[];
    final after = <Ticket>[];
    for (final t in desk.tickets.where((t) => !t.isSolved && t.isUnassigned)) {
      final agent = suggestAgent(all, desk.agents, t.topic);
      if (agent == null) continue;
      final next = t.assignTo(agent.id, agent.name, meId, now);
      before.add(t);
      after.add(next);
      all = [for (final x in all) x.id == t.id ? next : x];
    }
    if (after.isEmpty) {
      context.toast('Everyone is away or at capacity');
    } else {
      context.saveTickets(
        after,
        '${after.length} tickets handed out',
        previous: before,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final free = desk.tickets.where((t) => !t.isSolved && t.isUnassigned);
    final report = Report(desk.tickets, desk.policies, DateTime.now());
    final online = desk.agents.where((a) => a.online).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Team')),
      body: CollectionView<Agent>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (free.isNotEmpty)
              AppCard(
                color: context.colors.primary.withValues(alpha: 0.08),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    Text(
                      '${free.length} ${free.length == 1 ? 'ticket has' : 'tickets have'} '
                      'no owner',
                      style: context.text.titleMedium,
                    ),
                    if (desk.can(Permission.assignOthers))
                      FilledButton.icon(
                        onPressed: () => _distribute(context),
                        icon: const Icon(Icons.shuffle_rounded, size: 20),
                        label: const Text('Hand out by load and topic'),
                      )
                    else
                      const Text('A team lead can hand them out.'),
                  ],
                ),
              ),
            SectionHeader('$online of ${desk.agents.length} online'),
            for (final a in desk.agents)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.sm),
                child: _AgentCard(
                  agent: a,
                  load: activeLoad(desk.tickets, a.id),
                  solved: report.solvedBy(a.id),
                  rating: report.satisfactionOf(a.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AgentCard extends StatelessWidget {
  const _AgentCard({
    required this.agent,
    required this.load,
    required this.solved,
    required this.rating,
  });

  final Agent agent;
  final int load;
  final int solved;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    final share = agent.capacity == 0 ? 1.0 : load / agent.capacity;
    final color = share >= 1
        ? context.colors.error
        : share >= 0.75
        ? const Color(0xFFB45309)
        : context.colors.primary;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      onTap: () => context.push<void>(AgentPage(id: agent.id)),
      child: Column(
        spacing: Gap.md,
        children: [
          Row(
            spacing: Gap.md,
            children: [
              PresenceAvatar(agent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      agent.id == meId ? '${agent.name} (you)' : agent.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${agent.team.label} · $solved solved this week',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              if (rating != null)
                Pill(
                  rating!.toStringAsFixed(1),
                  icon: Icons.star_rounded,
                  color: const Color(0xFFB45309),
                ),
            ],
          ),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: share.clamp(0.0, 1.0),
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.14),
                  ),
                ),
              ),
              Text('$load of ${agent.capacity}', style: muted),
            ],
          ),
        ],
      ),
    );
  }
}

/// Avatar with an online dot.
class PresenceAvatar extends StatelessWidget {
  const PresenceAvatar(this.agent, {super.key, this.size = 44});

  final Agent agent;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: agent.online ? 'Online' : 'Away',
    child: Stack(
      children: [
        Avatar(agent.name, size: size),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: size * 0.3,
            height: size * 0.3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: agent.online
                  ? const Color(0xFF16A34A)
                  : const Color(0xFF94A3B8),
              border: Border.all(color: context.colors.surface, width: 2),
            ),
          ),
        ),
      ],
    ),
  );
}
