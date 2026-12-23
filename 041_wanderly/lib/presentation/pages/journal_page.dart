import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';
import '../travel_context.dart';

const _moods = [
  (Icons.sentiment_very_dissatisfied_rounded, 'Rough'),
  (Icons.sentiment_dissatisfied_rounded, 'Tiring'),
  (Icons.sentiment_neutral_rounded, 'Fine'),
  (Icons.sentiment_satisfied_rounded, 'Good'),
  (Icons.sentiment_very_satisfied_rounded, 'Unforgettable'),
];

class JournalPage extends StatelessWidget {
  const JournalPage({super.key, required this.tripId});

  final String tripId;

  Future<void> _write(BuildContext context, Trip trip, int day) async {
    final entry = await context.sheet<JournalEntry>(
      (_) => _EntrySheet(
        day: day,
        date: trip.dateOf(day),
        entry: trip.journal.where((j) => j.day == day).firstOrNull,
      ),
    );
    if (entry != null && context.mounted) {
      await context.updateTrip(tripId, (t) => t.withJournal(entry));
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    if (trip == null) return const Scaffold();
    final today = DateTime.now().dateOnly;
    final started = [
      for (var day = 0; day < trip.days; day++)
        if (!trip.dateOf(day).isAfter(today)) day,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Journal')),
      body: started.isEmpty
          ? EmptyState(
              icon: Icons.auto_stories_outlined,
              title: 'The story starts ${Fmt.dayMonth(trip.start)}',
              message: 'Each day of the trip gets a page here once it begins.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              children: [
                Text(trip.title, style: context.text.headlineSmall),
                Text('${trip.journal.length} of ${trip.days} days written'),
                const SizedBox(height: 18),
                for (final day in started)
                  _DayPage(
                    trip: trip,
                    day: day,
                    onTap: () => _write(context, trip, day),
                  ),
              ],
            ),
    );
  }
}

class _DayPage extends StatelessWidget {
  const _DayPage({required this.trip, required this.day, required this.onTap});

  final Trip trip;
  final int day;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final entry = trip.journal.where((j) => j.day == day).firstOrNull;
    final highlights = trip.agenda(day).map((a) => a.title).join(', ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Day ${day + 1}, ${Fmt.weekday(trip.dateOf(day))}',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ),
                if (entry != null)
                  Icon(
                    _moods[entry.mood - 1].$1,
                    semanticLabel: _moods[entry.mood - 1].$2,
                    color: context.colors.tertiary,
                  )
                else
                  const Icon(Icons.edit_outlined, size: 20),
              ],
            ),
            Text(
              entry?.text ?? 'What do you want to remember?',
              style: context.text.bodyLarge?.copyWith(
                height: 1.45,
                color: entry == null ? context.colors.onSurfaceVariant : null,
              ),
            ),
            if (highlights.isNotEmpty)
              Text(
                highlights,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet({required this.day, required this.date, this.entry});

  final int day;
  final DateTime date;
  final JournalEntry? entry;

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  late final _text = TextEditingController(text: widget.entry?.text);
  late int _mood = widget.entry?.mood ?? 4;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text(Fmt.weekday(widget.date), style: context.text.titleLarge),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, (icon, label)) in _moods.indexed)
            IconButton(
              tooltip: label,
              isSelected: _mood == i + 1,
              iconSize: 34,
              color: _mood == i + 1
                  ? context.colors.tertiary
                  : context.colors.onSurfaceVariant.withValues(alpha: 0.6),
              onPressed: () => setState(() => _mood = i + 1),
              icon: Icon(icon),
            ),
        ],
      ),
      TextField(
        key: const ValueKey('journalText'),
        controller: _text,
        minLines: 4,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'How was the day?'),
      ),
      FilledButton(
        onPressed: () => context.pop(
          JournalEntry(day: widget.day, text: _text.text.trim(), mood: _mood),
        ),
        child: const Text('Save entry'),
      ),
    ],
  );
}
