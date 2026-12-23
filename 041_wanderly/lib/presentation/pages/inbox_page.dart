import 'package:wanderly/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/kinds.dart';
import 'booking_page.dart';
import 'packing_page.dart';
import 'settings_page.dart';
import 'spending_page.dart';
import 'travellers_page.dart';
import 'trip_detail_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Alert alert) {
    context.read<PreferencesCubit>().markRead([alert.id]);
    context.push<void>(switch (alert.kind) {
      AlertKind.departure => PackingPage(tripId: alert.tripId),
      AlertKind.refund ||
      AlertKind.payment => BookingPage(bookingId: alert.bookingId!),
      AlertKind.budget => SpendingPage(tripId: alert.tripId),
      AlertKind.clash => TripDetailPage(tripId: alert.tripId),
      AlertKind.passport => const TravelSettingsPage(),
      AlertKind.settle => TravellersPage(tripId: alert.tripId),
    });
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts();
    final read = context.watch<PreferencesCubit>().state.readAlerts;
    final hasUnread = alerts.any((a) => !read.contains(a.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead([
                    for (final a in alerts) a.id,
                  ])
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: alerts.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All clear',
              message:
                  'Deadlines, payments and clashes in your plans show up here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: alerts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _AlertCard(
                alert: alerts[i],
                isRead: read.contains(alerts[i].id),
                onTap: () => _open(context, alerts[i]),
              ),
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.isRead,
    required this.onTap,
  });

  final Alert alert;
  final bool isRead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        KindBadge(icon: alert.kind.icon, color: alert.kind.color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(alert.title, style: context.text.titleSmall),
              Text(
                alert.body,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        CircleAvatar(
          radius: 4,
          backgroundColor: isRead ? Colors.transparent : alert.kind.color,
        ),
      ],
    ),
  );
}
