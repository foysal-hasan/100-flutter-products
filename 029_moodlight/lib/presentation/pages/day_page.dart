import 'package:moodlight/core/core.dart';

import '../../domain/mood_stats.dart';
import '../widgets/entry_card.dart';
import '../widgets/fields.dart';
import '../widgets/mood_context.dart';
import '../widgets/reflection_card.dart';
import 'check_in_page.dart';

/// Everything written on one day.
class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final entries = entriesOn(day, context.entries);
    final reflections = context.reflections
        .where((r) => r.at.isSameDay(day))
        .toList();
    final now = DateTime.now();
    final average = averageMood(entries);
    return Scaffold(
      appBar: AppBar(title: Text(Fmt.pattern('EEEE, d MMMM', day))),
      bottomNavigationBar: BottomAction(
        label: 'Add a check-in',
        icon: Icons.add_rounded,
        onPressed: () => context.push<void>(
          CheckInPage(
            at: day.isSameDay(now)
                ? now
                : DateTime(day.year, day.month, day.day, 20),
          ),
        ),
      ),
      body: entries.isEmpty && reflections.isEmpty
          ? const EmptyState(
              icon: Icons.edit_calendar_rounded,
              title: 'Nothing here yet',
              message: 'You can still add how this day felt.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                if (entries.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(
                      'Average ${average!.toStringAsFixed(1)} of 5 from ${entries.length} check-ins',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                for (final entry in entries)
                  EntryCard(entry: entry, showsDate: false),
                for (final reflection in reflections)
                  ReflectionCard(reflection: reflection),
              ],
            ),
    );
  }
}
