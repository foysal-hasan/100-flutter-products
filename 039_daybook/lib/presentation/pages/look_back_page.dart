import 'dart:math' as math;

import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/letter.dart';
import '../diary_context.dart';
import '../widgets/entry_tile.dart';
import 'entry_page.dart';
import 'letters_page.dart';
import 'reader_page.dart';

/// On this day, letters to yourself, a random page and the diary as a book.
class LookBackPage extends StatefulWidget {
  const LookBackPage({super.key});

  /// Memories of today plus letters that can be opened, for the tab badge.
  static int newCount(BuildContext context) =>
      onThisDay(context.watchEntries(), DateTime.now()).length +
      waitingLetters(
        context.watch<CollectionCubit<Letter>>().state.items,
        DateTime.now(),
      ).length;

  @override
  State<LookBackPage> createState() => _LookBackPageState();
}

class _LookBackPageState extends State<LookBackPage> {
  DateTime _day = DateTime.now().dateOnly;

  Future<void> _pick() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (day != null && mounted) setState(() => _day = day);
  }

  void _random(List<DiaryEntry> entries) {
    final entry = entries[math.Random().nextInt(entries.length)];
    context.push<void>(EntryPage(entryId: entry.id));
  }

  @override
  Widget build(BuildContext context) {
    final waiting = waitingLetters(
      context.watch<CollectionCubit<Letter>>().state.items,
      DateTime.now(),
    ).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Look back'),
        actions: [
          IconButton(
            tooltip: 'Choose another day',
            onPressed: _pick,
            icon: const Icon(Icons.event_rounded),
          ),
        ],
      ),
      body: CollectionView<DiaryEntry>(
        builder: (context, items) {
          final memories = onThisDay(items, _day);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              Row(
                spacing: 10,
                children: [
                  _Door(
                    icon: Icons.mail_outline_rounded,
                    title: 'Letters',
                    body: waiting > 0 ? '$waiting to open' : 'To future you',
                    onTap: () => context.push<void>(const LettersPage()),
                  ),
                  _Door(
                    icon: Icons.shuffle_rounded,
                    title: 'Surprise',
                    body: 'Any page',
                    onTap: items.isEmpty ? null : () => _random(items),
                  ),
                  _Door(
                    icon: Icons.menu_book_rounded,
                    title: 'Read',
                    body: 'As a book',
                    onTap: items.isEmpty
                        ? null
                        : () => context.push<void>(const ReaderPage()),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                _day.isSameDay(DateTime.now()) ? 'On this day' : 'On that day',
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(
                Fmt.pattern('d MMMM', _day),
                style: context.text.displaySmall,
              ),
              if (memories.isEmpty)
                const EmptyState(
                  icon: Icons.hourglass_empty_rounded,
                  title: 'No memories yet',
                  message:
                      'Entries from this date in earlier years appear here.',
                ),
              for (final e in memories) ...[
                const SizedBox(height: 20),
                Text(
                  '${countLabel(_day.year - e.date.year, 'year')} ago',
                  style: context.text.titleMedium?.copyWith(
                    color: context.colors.tertiary,
                  ),
                ),
                EntryTile(entry: e),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Door extends StatelessWidget {
  const _Door({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary),
          const SizedBox(height: 14),
          Text(title, style: context.text.titleSmall),
          Text(
            body,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
