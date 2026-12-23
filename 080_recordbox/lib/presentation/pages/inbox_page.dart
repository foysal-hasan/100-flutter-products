import 'package:recordbox/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/crate_actions.dart';
import '../cubits/crate_prefs.dart';
import 'record_page.dart';
import 'shelf_page.dart';
import 'stylus_page.dart';
import 'want_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<CratePrefsCubit>();
    final alerts = alertsFor(
      context.watchCrate(),
      now: DateTime.now(),
      cleanEvery: prefs.state.cleanEvery,
      money: (cents) => context.money(cents, short: true),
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
              title: 'All in order',
              message:
                  'Late loans, copies within your limit and records to clean '
                  'show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _AlertCard(alert: alerts[i]),
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.alert});

  final Alert alert;

  Widget get _page => switch (alert.kind) {
    AlertKind.match => WantPage(id: alert.targetId!),
    AlertKind.loan || AlertKind.clean => RecordPage(id: alert.targetId!),
    AlertKind.stylus => const StylusPage(),
    AlertKind.shelf => ShelfPage(id: alert.targetId!),
  };

  IconData get _icon => switch (alert.kind) {
    AlertKind.match => Icons.sell_rounded,
    AlertKind.loan => Icons.handshake_rounded,
    AlertKind.clean => Icons.water_drop_rounded,
    AlertKind.stylus => Icons.straighten_rounded,
    AlertKind.shelf => Icons.shelves,
  };

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey(alert.id),
    onDismissed: (_) {
      final prefs = context.read<CratePrefsCubit>()..dismiss([alert.id]);
      context.undoable('Cleared', () => prefs.restore(alert.id));
    },
    child: AppCard(
      onTap: () => context.push<void>(_page),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _icon,
            color: alert.isUrgent
                ? context.colors.error
                : alert.kind == AlertKind.match
                ? context.positive
                : context.colors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: context.text.titleMedium),
                const SizedBox(height: 2),
                Text(
                  alert.body,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
