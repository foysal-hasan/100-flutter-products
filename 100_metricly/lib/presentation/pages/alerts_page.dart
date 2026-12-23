import 'package:metricly/core/core.dart';

import '../../domain/access.dart';
import '../../domain/library.dart';
import '../../domain/metric.dart';
import '../../domain/period.dart';
import '../board.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/metric_widgets.dart';
import 'alert_form.dart';
import 'metric_page.dart';
import '../../domain/alert.dart';

/// Alerts that fired in the last 30 days, and the rules behind them.
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key, this.startWithRules = false});

  final bool startWithRules;

  @override
  Widget build(BuildContext context) {
    final board = Board.watch(context);
    final canEdit = board.can(Permission.editAlerts);
    return DefaultTabController(
      length: 2,
      initialIndex: startWithRules ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Alerts'),
          actions: [
            TextButton(
              onPressed: board.unseenHits == 0
                  ? null
                  : () => context.read<PrefsCubit>().markSeen(
                      board.hits.map((h) => h.id),
                    ),
              child: const Text('Mark all read'),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: 'Inbox ${board.hits.length}'),
              Tab(text: 'Rules ${board.rules.length}'),
            ],
          ),
        ),
        floatingActionButton: canEdit
            ? FloatingActionButton.extended(
                heroTag: 'new_rule',
                onPressed: () => context.sheet<void>((_) => const AlertForm()),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Rule'),
              )
            : null,
        body: TabBarView(
          children: [
            board.hits.isEmpty
                ? const EmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: 'All calm',
                    message: 'No rule fired in the last 30 days.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(top: 8, bottom: 96),
                    itemCount: board.hits.length,
                    separatorBuilder: (_, _) => const Divider(indent: 72),
                    itemBuilder: (_, i) => _HitRow(
                      board.hits[i],
                      unread: !board.prefs.seen.contains(board.hits[i].id),
                    ),
                  ),
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                if (!canEdit)
                  const RoleNotice('Viewers cannot change alert rules.'),
                for (final r in board.rules)
                  _RuleCard(r, board: board, canEdit: canEdit),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HitRow extends StatelessWidget {
  const _HitRow(this.hit, {required this.unread});

  final AlertHit hit;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final note = context
        .watch<CollectionCubit<Annotation>>()
        .items
        .where((n) => n.date.isSameDay(hit.date))
        .firstOrNull;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: context.colors.primary.withValues(alpha: 0.13),
        child: Icon(
          hit.rule.metric.icon,
          color: context.colors.primary,
          size: 20,
        ),
      ),
      title: Text(
        '${hit.rule.metric.label} at ${hit.rule.metric.format(hit.value)}'
        '${hit.rule.condition.isRelative ? ' (${changeText(hit.delta)})' : ''}',
        style: context.text.titleSmall,
      ),
      subtitle: Text(
        '${Fmt.weekday(hit.date)} · ${hit.rule.summary}'
        '${note == null ? '' : '\nNote: ${note.text}'}',
      ),
      trailing: unread
          ? Badge(backgroundColor: context.colors.primary, smallSize: 9)
          : null,
      onTap: () {
        context.read<PrefsCubit>().markSeen([hit.id]);
        context.push<void>(MetricPage(metric: hit.rule.metric));
      },
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard(this.rule, {required this.board, required this.canEdit});

  final AlertRule rule;
  final Board board;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final fired = rule
        .hits(board.stats, Period.lastDays(30, board.lastDay))
        .length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 6, 10, 6),
          title: Text(rule.summary),
          subtitle: Text(
            rule.isOn
                ? 'Fired on $fired of the last 30 days'
                : 'Off. Would have fired on $fired days.',
          ),
          trailing: Switch(
            value: rule.isOn,
            onChanged: canEdit
                ? (v) => context.store<AlertRule>(
                    rule.copyWith(isOn: v),
                    isNew: false,
                    log:
                        'turned ${v ? 'on' : 'off'} the alert '
                        '"${rule.summary}"',
                  )
                : null,
          ),
          onTap: canEdit
              ? () => context.sheet<void>((_) => AlertForm(rule: rule))
              : null,
        ),
      ),
    );
  }
}
