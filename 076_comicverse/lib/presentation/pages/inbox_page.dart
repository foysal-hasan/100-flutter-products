import 'package:comicverse/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/library_view.dart';
import 'box_page.dart';
import 'issue_page.dart';
import 'list_page.dart';
import 'manage_pulls_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<ReaderPrefsCubit>();
    final alerts = alertsFor(
      context.watchLibrary(),
      now: DateTime.now(),
      budgetCents: prefs.state.budgetCents,
      dismissed: prefs.state.dismissed,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (alerts.isNotEmpty)
            TextButton(
              onPressed: () => prefs.dismiss(alerts.map((a) => a.id)),
              child: const Text('Clear all'),
            ),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message:
                  'New releases, long holds, full boxes and finished lists '
                  'show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (_, i) => _AlertTile(alert: alerts[i]),
            ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert});

  final Alert alert;

  Widget get _target => switch (alert.kind) {
    AlertKind.release ||
    AlertKind.overdue => IssuePage(ref: IssueRef.parse(alert.targetId!)),
    AlertKind.budget => const ManagePullsPage(),
    AlertKind.box => BoxPage(id: alert.targetId!),
    AlertKind.list => ListPage(id: alert.targetId!),
  };

  IconData get _icon => switch (alert.kind) {
    AlertKind.release => Icons.new_releases_outlined,
    AlertKind.overdue => Icons.hourglass_bottom_rounded,
    AlertKind.budget => Icons.savings_outlined,
    AlertKind.box => Icons.inventory_2_outlined,
    AlertKind.list => Icons.emoji_events_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final isUrgent =
        alert.kind == AlertKind.overdue || alert.kind == AlertKind.budget;
    final tone = isUrgent ? context.colors.error : context.colors.primary;
    return Dismissible(
      key: ValueKey(alert.id),
      background: ColoredBox(color: context.colors.outlineVariant),
      onDismissed: (_) {
        final prefs = context.read<ReaderPrefsCubit>()..dismiss([alert.id]);
        context.undoable('Alert cleared', () => prefs.restore(alert.id));
      },
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: tone.withValues(alpha: 0.13),
          child: Icon(_icon, color: tone, size: 22),
        ),
        title: Text(alert.title, style: context.text.titleMedium),
        subtitle: Text(alert.body),
        onTap: () => context.push<void>(_target),
      ),
    );
  }
}
