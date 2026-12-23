import 'package:showtime/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';
import '../widgets/office_view.dart';
import 'movie_page.dart';
import 'review_form_page.dart';
import 'ticket_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<ViewerPrefsCubit>();
    final alerts = alertsFor(
      context.watchOffice(),
      now: DateTime.now(),
      reminderHours: prefs.state.reminderHours,
      rewards: context.watch<CollectionCubit<Reward>>().items,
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
              title: 'Nothing new',
              message:
                  'Reminders, openings of films you saved and rewards arrive '
                  'here.',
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

  void _open(BuildContext context) {
    switch (alert.kind) {
      case AlertKind.reminder:
        context.push<void>(TicketPage(id: alert.targetId!));
      case AlertKind.nowShowing:
        context.push<void>(MoviePage(id: alert.targetId!));
      case AlertKind.review:
        context.push<void>(ReviewFormPage(movieId: alert.targetId!));
      case AlertKind.reward:
        context.pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ValueKey(alert.id),
    onDismissed: (_) {
      final prefs = context.read<ViewerPrefsCubit>()..dismiss([alert.id]);
      context.undoable('Cleared', () => prefs.restore(alert.id));
    },
    child: AppCard(
      onTap: () => _open(context),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (alert.kind) {
              AlertKind.reminder => Icons.alarm_rounded,
              AlertKind.nowShowing => Icons.local_movies_rounded,
              AlertKind.review => Icons.rate_review_outlined,
              AlertKind.reward => Icons.workspace_premium_rounded,
            },
            color: alert.kind == AlertKind.reminder
                ? context.amber
                : context.colors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert.title, style: context.text.titleMedium),
                const SizedBox(height: 4),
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
