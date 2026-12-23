import 'package:fastwindow/core/core.dart';

import '../../domain/updates.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fast_context.dart';
import '../widgets/layout.dart';
import 'challenges_page.dart';
import 'water_page.dart';
import 'week_page.dart';

/// Updates that appeared since the page was last opened.
int unreadUpdates(BuildContext context) {
  final seen =
      context.prefs.updatesSeenAt ??
      DateTime.now().subtract(const Duration(days: 7));
  return context.updates.where((u) => u.at.isAfter(seen)).length;
}

class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsCubit>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => prefs.markUpdatesSeen(),
    );
  }

  void _open(FastUpdate update) {
    switch (update.kind) {
      case UpdateKind.goal || UpdateKind.longFast || UpdateKind.planned:
        context.pop<void>();
      case UpdateKind.water:
        context.push<void>(WaterPage(day: DateTime.now()));
      case UpdateKind.challenge:
        context.push<void>(const ChallengesPage());
      case UpdateKind.recap:
        context.push<void>(WeekPage(monday: _mondayBefore(update.at)));
    }
  }

  static DateTime _mondayBefore(DateTime at) =>
      DateTime(at.year, at.month, at.day - 7);

  @override
  Widget build(BuildContext context) {
    final updates = context.updates;
    return Scaffold(
      appBar: AppBar(title: const Text('Updates')),
      body: updates.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing new',
              message: 'Goals, challenges and weekly recaps appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              itemCount: updates.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final update = updates[i];
                final (icon, color) = switch (update.kind) {
                  UpdateKind.goal => (
                    Icons.check_circle_rounded,
                    context.colors.tertiary,
                  ),
                  UpdateKind.longFast => (
                    Icons.warning_amber_rounded,
                    context.colors.error,
                  ),
                  UpdateKind.planned => (
                    Icons.schedule_rounded,
                    context.colors.primary,
                  ),
                  UpdateKind.water => (Icons.water_drop_rounded, waterColor),
                  UpdateKind.challenge => (
                    Icons.emoji_events_rounded,
                    const Color(0xFFD1A52C),
                  ),
                  UpdateKind.recap => (
                    Icons.insights_rounded,
                    context.colors.tertiary,
                  ),
                };
                return InfoRow(
                  leading: TintedIcon(icon, color: color),
                  title: update.title,
                  subtitle: update.body,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(update),
                );
              },
            ),
    );
  }
}
