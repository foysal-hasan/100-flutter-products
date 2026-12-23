import 'package:calmspace/core/core.dart';

import '../../domain/meditation.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/check_in_sheet.dart';
import '../widgets/mood_chart.dart';
import '../widgets/mood_style.dart';

/// Mood over time, common feelings and what tends to help.
class MoodPage extends StatelessWidget {
  const MoodPage({super.key});

  void _delete(BuildContext context, CheckIn checkIn) {
    final cubit = context.read<CollectionCubit<CheckIn>>()..remove(checkIn.id);
    context.undoToast('Check-in removed', () => cubit.add(checkIn));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mood'),
      actions: [
        IconButton(
          tooltip: 'Check in',
          onPressed: () => context.sheet<void>((_) => const CheckInSheet()),
          icon: const Icon(Icons.add_reaction_outlined),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<CheckIn>(
      empty: const EmptyState(
        icon: Icons.add_reaction_outlined,
        title: 'No check-ins yet',
        message: 'A few seconds a day is enough to see a pattern.',
      ),
      builder: (context, items) {
        final checkIns = [...items]..sort((a, b) => b.date.compareTo(a.date));
        final days = moodByDay(checkIns, DateTime.now());
        final counts = {
          for (final mood in Mood.values)
            mood: checkIns.where((c) => c.feelings.contains(mood)).length,
        };
        final helps = whatHelps(context.watchSittings());
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Last two weeks', style: context.text.titleMedium),
                  const SizedBox(height: Gap.lg),
                  MoodChart(days),
                ],
              ),
            ),
            const SectionHeader('What helps you'),
            if (helps.isEmpty)
              Text(
                'Rate how you feel before and after a session twice, and it shows up here.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              )
            else
              AppCard(
                child: Column(
                  spacing: 14,
                  children: [for (final lift in helps.take(4)) _LiftRow(lift)],
                ),
              ),
            const SectionHeader('Often felt'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.sm,
              children: [
                for (final MapEntry(:key, :value) in counts.entries)
                  if (value > 0)
                    Pill('${key.label} $value', icon: moodIcon(key)),
              ],
            ),
            const SectionHeader('Check-ins'),
            for (final c in checkIns)
              ListTile(
                contentPadding: EdgeInsets.zero,
                onTap: () =>
                    context.sheet<void>((_) => CheckInSheet(checkIn: c)),
                leading: CircleAvatar(
                  backgroundColor: levelColor(c.level).withValues(alpha: 0.18),
                  child: Icon(levelIcon(c.level), color: levelColor(c.level)),
                ),
                title: Text(
                  [
                    c.label,
                    for (final f in c.feelings) f.label.toLowerCase(),
                  ].join(', '),
                ),
                subtitle: Text(
                  '${Fmt.weekday(c.date)}${c.note.isEmpty ? '' : '\n${c.note}'}',
                ),
                trailing: IconButton(
                  tooltip: 'Remove check-in',
                  onPressed: () => _delete(context, c),
                  icon: const Icon(Icons.close_rounded, size: 18),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _LiftRow extends StatelessWidget {
  const _LiftRow(this.lift);

  final MoodLift lift;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              lift.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
          Text(
            '${lift.average >= 0 ? '+' : ''}${lift.average.toStringAsFixed(1)} over ${lift.count} sits',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      LinearProgressIndicator(
        value: (lift.average / 2).clamp(0, 1),
        minHeight: 7,
        borderRadius: BorderRadius.circular(4),
        color: context.colors.tertiary,
      ),
    ],
  );
}
