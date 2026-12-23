import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/report.dart';
import '../../domain/ticket.dart';
import '../desk.dart';
import '../widgets/pickers.dart';
import '../widgets/ticket_row.dart';
import 'team_page.dart';

class AgentPage extends StatelessWidget {
  const AgentPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final agent = desk.agent(id);
    if (agent == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Agent not found',
        ),
      );
    }
    final cubit = context.read<CollectionCubit<Agent>>();
    final manages = desk.can(Permission.manageTeam);
    final report = Report(
      desk.tickets,
      desk.policies,
      DateTime.now(),
      days: 30,
    );
    final mine = desk.tickets.where((t) => t.assigneeId == id && !t.isMerged);
    final active = mine.where((t) => !t.isSolved).toList();
    final solved = mine.where((t) => t.isSolved).toList();
    final rating = report.satisfactionOf(id);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              PresenceAvatar(agent, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(agent.name, style: context.text.headlineSmall),
                    Text(
                      '${agent.team.label} team · '
                      '${agent.online ? 'online' : 'away'}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Active', value: '${active.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Solved (30d)',
                  value: '${report.solvedBy(id)}',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Rating',
                  value: rating?.toStringAsFixed(1) ?? '-',
                ),
              ),
            ],
          ),
          const SectionHeader('Availability'),
          if (!manages && id != meId)
            const RoleNotice('Only admins change other agents.'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Takes new tickets'),
                  subtitle: const Text('Auto-assign skips agents who are away'),
                  value: agent.online,
                  onChanged: manages || id == meId
                      ? (v) => cubit.update(agent.copyWith(online: v))
                      : null,
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Capacity'),
                  subtitle: const Text('Active tickets at once'),
                  trailing: manages
                      ? QuantityStepper(
                          value: agent.capacity,
                          max: 30,
                          onChanged: (v) =>
                              cubit.update(agent.copyWith(capacity: v)),
                        )
                      : Text(
                          '${agent.capacity}',
                          style: context.text.titleMedium,
                        ),
                ),
                if (manages) ...[
                  const Divider(indent: 16),
                  ListTile(
                    title: const Text('Team'),
                    trailing: DropdownButton<Topic>(
                      value: agent.team,
                      underline: const SizedBox(),
                      items: [
                        for (final t in Topic.values)
                          DropdownMenuItem(value: t, child: Text(t.label)),
                      ],
                      onChanged: (t) => cubit.update(agent.copyWith(team: t)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Active tickets'),
          TicketGroup(
            _byDeadline(desk, active),
            emptyText: 'Free to take new tickets',
          ),
          if (solved.isNotEmpty) ...[
            const SectionHeader('Recently solved'),
            TicketGroup(solved.take(5).toList()),
          ],
        ],
      ),
    );
  }

  static List<Ticket> _byDeadline(Desk desk, List<Ticket> tickets) =>
      [...tickets]
        ..sort((a, b) => desk.sla(a).left.compareTo(desk.sla(b).left));
}
