import 'package:radiogarden/core/core.dart';

import '../../domain/alerts.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';
import 'program_page.dart';
import 'recording_page.dart';
import 'recordings_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<RadioPrefsCubit>();
    final alerts = alertsFor(
      context.watchAir(),
      now: DateTime.now(),
      aheadHours: prefs.state.aheadHours,
      limitMegabytes: prefs.state.storageMegabytes,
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
              title: 'All quiet',
              message: 'Shows you follow and finished recordings turn up here.',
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

  @override
  Widget build(BuildContext context) {
    final (icon, page) = switch (alert.kind) {
      AlertKind.onAir => (
        Icons.sensors_rounded,
        ProgramPage(id: alert.targetId!) as Widget,
      ),
      AlertKind.soon => (
        Icons.schedule_rounded,
        ProgramPage(id: alert.targetId!),
      ),
      AlertKind.recorded => (
        Icons.play_circle_outline_rounded,
        RecordingPage(id: alert.targetId!),
      ),
      AlertKind.storage => (Icons.sd_storage_outlined, const RecordingsPage()),
    };
    return Dismissible(
      key: ValueKey(alert.id),
      onDismissed: (_) {
        final prefs = context.read<RadioPrefsCubit>()..dismiss([alert.id]);
        context.undoable('Cleared', () => prefs.restore(alert.id));
      },
      child: AppCard(
        onTap: () => context.push<void>(page),
        child: Row(
          children: [
            Icon(
              icon,
              color: alert.kind == AlertKind.onAir
                  ? context.colors.tertiary
                  : context.colors.primary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(alert.title, style: context.text.titleMedium),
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
}
