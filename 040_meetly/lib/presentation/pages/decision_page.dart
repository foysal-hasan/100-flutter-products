import 'package:meetly/core/core.dart';

import '../../domain/meeting.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import '../widgets/decision_sheet.dart';
import 'meeting_page.dart';

/// A decision with its reason, origin and what it replaced.
class DecisionPage extends StatelessWidget {
  const DecisionPage({
    super.key,
    required this.meetingId,
    required this.decisionId,
  });

  final String meetingId;
  final String decisionId;

  void _delete(BuildContext context, Meeting meeting) {
    context
      ..updateWithUndo(
        meeting,
        meeting.copyWith(
          decisions: [
            for (final d in meeting.decisions)
              if (d.id != decisionId) d,
          ],
        ),
        'Decision removed',
      )
      ..pop<void>();
  }

  /// Only decisions made later can overrule this one.
  Future<void> _replace(
    BuildContext context,
    Meeting meeting,
    Decision decision,
    List<(Meeting, Decision)> all,
  ) async {
    final newer = [
      for (final (m, d) in all)
        if (d.id != decision.id &&
            d.isActive &&
            !m.start.isBefore(meeting.start))
          (m, d),
    ];
    final id = await context.sheet<String>(
      (_) => _ReplaceSheet(options: newer),
    );
    if (id == null || !context.mounted) return;
    context.updateWithUndo(
      meeting,
      meeting.withDecision(decision.copyWith(replacedBy: id)),
      'Marked as replaced',
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = [
      for (final m in context.watchMeetings())
        for (final d in m.decisions) (m, d),
    ];
    final own = all.where((x) => x.$2.id == decisionId).firstOrNull;
    if (own == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.gavel_rounded,
          title: 'This decision was removed',
        ),
      );
    }
    final (meeting, decision) = own;
    final newer = all.where((x) => x.$2.id == decision.replacedBy).firstOrNull;
    final older = all.where((x) => x.$2.replacedBy == decision.id).toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit decision',
            onPressed: () => editDecision(context, meeting, decision),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete decision',
            onPressed: () => _delete(context, meeting),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: decision.isActive
                ? const Pill('Valid', icon: Icons.check_rounded)
                : Pill(
                    'Replaced',
                    icon: Icons.history_rounded,
                    color: context.alert,
                  ),
          ),
          const SizedBox(height: 14),
          Text(decision.text, style: context.text.headlineMedium),
          const SizedBox(height: 20),
          Text(
            'Why',
            style: context.text.labelLarge?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            decision.reason.isEmpty
                ? 'No reason was written down.'
                : decision.reason,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: 24),
          ListCard(
            children: [
              if (decision.ownerId.isNotEmpty)
                ListTile(
                  leading: Avatar(
                    context.personName(decision.ownerId),
                    size: 36,
                  ),
                  title: Text(context.personName(decision.ownerId)),
                  subtitle: const Text('Made the decision'),
                ),
              ListTile(
                leading: const Icon(Icons.groups_outlined),
                title: Text(meeting.title),
                subtitle: Text(Fmt.date(meeting.start)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push<void>(MeetingPage(meetingId: meeting.id)),
              ),
              for (final (label, other) in [
                if (newer != null) ('Replaced by', newer),
                for (final o in older) ('Replaces', o),
              ])
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded),
                  title: Text(other.$2.text),
                  subtitle: Text('$label, ${Fmt.date(other.$1.start)}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(
                    DecisionPage(
                      meetingId: other.$1.id,
                      decisionId: other.$2.id,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (decision.isActive)
            OutlinedButton.icon(
              onPressed: () => _replace(context, meeting, decision, all),
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text('Replaced by a newer decision'),
            )
          else
            OutlinedButton.icon(
              onPressed: () => context.meetingsCubit.update(
                meeting.withDecision(decision.copyWith(replacedBy: '')),
              ),
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Mark as valid again'),
            ),
        ],
      ),
    );
  }
}

class _ReplaceSheet extends StatelessWidget {
  const _ReplaceSheet({required this.options});

  final List<(Meeting, Decision)> options;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Which decision replaced it?', style: context.text.titleLarge),
      const SizedBox(height: 8),
      if (options.isEmpty)
        const Text('Record the newer decision in its meeting first.'),
      for (final (m, d) in options)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.gavel_rounded),
          title: Text(d.text),
          subtitle: Text('${m.title}, ${Fmt.date(m.start)}'),
          onTap: () => context.pop(d.id),
        ),
    ],
  );
}
