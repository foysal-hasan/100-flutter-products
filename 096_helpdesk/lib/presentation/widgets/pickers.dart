import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';

/// Lets the user choose who owns [tickets]. Resolves to an agent id, empty for
/// unassigned, or null when dismissed.
Future<String?> pickAssignee(BuildContext context, List<Ticket> tickets) =>
    context.sheet<String>((_) => _AssigneeSheet(tickets));

class _AssigneeSheet extends StatelessWidget {
  const _AssigneeSheet(this.tickets);

  final List<Ticket> tickets;

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    bool allowed(String id) =>
        tickets.every((t) => canAssign(desk.prefs.role, t, id));
    final suggested = suggestAgent(
      desk.tickets,
      desk.agents,
      tickets.first.topic,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Assign to', style: context.text.titleLarge),
        const SizedBox(height: Gap.xs),
        Text(
          desk.can(Permission.assignOthers)
              ? 'Load counts active tickets against capacity.'
              : 'Agents can take free tickets. Ask a team lead to reassign.',
          style: context.text.bodySmall,
        ),
        const SizedBox(height: Gap.sm),
        for (final a in desk.agents)
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: allowed(a.id),
            leading: Avatar(a.name, size: 38),
            title: Row(
              spacing: Gap.sm,
              children: [
                Flexible(
                  child: Text(
                    a.id == meId ? '${a.name} (you)' : a.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (a.id == suggested?.id) const Pill('Best fit'),
              ],
            ),
            subtitle: Text(
              '${a.team.label} · ${activeLoad(desk.tickets, a.id)} of '
              '${a.capacity}${a.online ? '' : ' · away'}',
            ),
            trailing: tickets.every((t) => t.assigneeId == a.id)
                ? Icon(Icons.check_rounded, color: context.colors.primary)
                : null,
            onTap: () => context.pop(a.id),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          enabled: allowed(''),
          leading: const CircleAvatar(
            radius: 19,
            child: Icon(Icons.person_off_outlined, size: 19),
          ),
          title: const Text('Unassigned'),
          onTap: () => context.pop(''),
        ),
      ],
    );
  }
}

/// Multi-select chips; an empty selection accepts everything.
class FilterChips<T> extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final Set<T> selected;
  final String Function(T value) labelOf;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.sm,
    runSpacing: Gap.sm,
    children: [
      for (final v in values)
        FilterChip(
          label: Text(
            labelOf(v),
            style: TextStyle(
              color: selected.contains(v)
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: selected.contains(v),
          onSelected: (on) => onChanged(
            on ? {...selected, v} : selected.where((s) => s != v).toSet(),
          ),
        ),
    ],
  );
}

/// Explains why an action is locked for the current role.
class RoleNotice extends StatelessWidget {
  const RoleNotice(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: Gap.lg),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      spacing: 10,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          size: 20,
          color: context.colors.primary,
        ),
        Expanded(child: Text(message, style: context.text.bodyMedium)),
      ],
    ),
  );
}
