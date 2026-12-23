import 'package:moodlight/core/core.dart';

import '../../domain/moments.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/layout.dart';
import '../widgets/mood_context.dart';
import 'activity_page.dart';
import 'day_page.dart';
import 'entry_page.dart';
import 'support_page.dart';

/// Moments that appeared since the page was last opened.
int unreadMoments(BuildContext context) {
  final seen =
      context.prefs.momentsSeenAt ??
      DateTime.now().subtract(const Duration(days: 7));
  return context.moments.where((m) => m.at.isAfter(seen)).length;
}

class MomentsPage extends StatefulWidget {
  const MomentsPage({super.key});

  @override
  State<MomentsPage> createState() => _MomentsPageState();
}

class _MomentsPageState extends State<MomentsPage> {
  @override
  void initState() {
    super.initState();
    final prefs = context.read<PrefsCubit>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => prefs.markMomentsSeen(),
    );
  }

  void _open(Moment moment) => switch (moment.kind) {
    MomentKind.support => context.push<void>(const SupportPage()),
    MomentKind.goal => context.push<void>(
      ActivityPage(activityId: moment.targetId!),
    ),
    MomentKind.memory => context.push<void>(
      EntryPage(entryId: moment.targetId!),
    ),
    MomentKind.recap || MomentKind.streak => context.push<void>(
      DayPage(
        day: DateTime(moment.at.year, moment.at.month, moment.at.day - 1),
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final moments = context.moments;
    return Scaffold(
      appBar: AppBar(title: const Text('Moments')),
      body: moments.isEmpty
          ? const EmptyState(
              icon: Icons.auto_awesome_rounded,
              title: 'Moments will gather here',
              message: 'Weekly recaps, goals and memories from your journal.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              itemCount: moments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final moment = moments[i];
                final (icon, color) = switch (moment.kind) {
                  MomentKind.recap => (
                    Icons.auto_graph_rounded,
                    context.colors.primary,
                  ),
                  MomentKind.goal => (
                    Icons.flag_rounded,
                    context.colors.tertiary,
                  ),
                  MomentKind.streak => (
                    Icons.local_fire_department_rounded,
                    const Color(0xFFE08A3C),
                  ),
                  MomentKind.memory => (
                    Icons.auto_awesome_rounded,
                    const Color(0xFFD2A017),
                  ),
                  MomentKind.support => (
                    Icons.volunteer_activism_rounded,
                    context.colors.primary,
                  ),
                };
                return InfoRow(
                  leading: TintedIcon(icon, color: color),
                  title: moment.title,
                  subtitle: moment.body,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _open(moment),
                );
              },
            ),
    );
  }
}
