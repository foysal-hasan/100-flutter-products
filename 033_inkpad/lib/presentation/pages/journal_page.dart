import 'package:inkpad/core/core.dart';

import '../../domain/journal.dart';
import '../../domain/note.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/journal_calendar.dart';
import '../widgets/note_actions.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  late DateTime _month = _currentMonth();

  static DateTime _currentMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void _openDay(DateTime day, Note? entry) => entry == null
      ? context.writeNote(journalDay: day)
      : context.openNote(entry);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Journal')),
    body: CollectionView<Note>(
      builder: (context, notes) {
        final now = DateTime.now();
        final entries = journalEntries(notes);
        final today = entries[now.dateOnly];
        final showPrompt = context.select((PrefsCubit c) => c.state.showPrompt);
        final inMonth =
            entries.entries
                .where(
                  (e) =>
                      e.key.year == _month.year && e.key.month == _month.month,
                )
                .toList()
              ..sort((a, b) => b.key.compareTo(a.key));
        final words = entries.values.fold<int>(0, (sum, n) => sum + n.words);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _TodayCard(
              entry: today,
              prompt: showPrompt ? promptFor(now) : null,
              onTap: () => _openDay(now.dateOnly, today),
            ),
            const SizedBox(height: Gap.md),
            Row(
              spacing: Gap.md,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Day streak',
                    value: '${journalStreak(entries, now)}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Longest',
                    value: '${longestStreak(entries)}',
                  ),
                ),
                Expanded(
                  child: StatTile(label: 'Words', value: Fmt.compact(words)),
                ),
              ],
            ),
            const SizedBox(height: Gap.md),
            JournalCalendar(
              month: _month,
              entries: entries,
              onDay: (day) => _openDay(day, entries[day]),
              onMonth: (month) => setState(() => _month = month),
            ),
            SectionHeader(Fmt.pattern('MMMM y', _month)),
            if (inMonth.isEmpty)
              const AppCard(
                child: Text('No entries. Tap a day above to write about it.'),
              ),
            for (final MapEntry(key: day, value: entry) in inMonth)
              _EntryRow(
                day: day,
                entry: entry,
                onTap: () => context.openNote(entry),
              ),
          ],
        );
      },
    ),
  );
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.entry,
    required this.prompt,
    required this.onTap,
  });

  final Note? entry;
  final String? prompt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF44340F),
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Fmt.pattern('EEEE, d MMMM', DateTime.now()),
              style: context.text.labelLarge?.copyWith(
                color: const Color(0xFFF5D67A),
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              entry?.displayTitle ?? prompt ?? 'How was today?',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.text.headlineSmall?.copyWith(
                color: Colors.white,
                height: 1.25,
              ),
            ),
            const SizedBox(height: Gap.lg),
            Row(
              spacing: Gap.sm,
              children: [
                const Icon(Icons.edit_rounded, size: 18, color: Colors.white),
                Text(
                  entry == null ? 'Write today' : 'Continue writing',
                  style: context.text.labelLarge?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({
    required this.day,
    required this.entry,
    required this.onTap,
  });

  final DateTime day;
  final Note entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 46,
            child: Column(
              children: [
                Text('${day.day}', style: context.text.titleLarge),
                Text(
                  Fmt.pattern('EEE', day),
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Text(
              entry.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    ),
  );
}
