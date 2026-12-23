import 'package:pageturner/core/core.dart';

import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/habit.dart';
import '../../domain/progress.dart';
import '../../domain/vocabulary.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../widgets/book_cover.dart';
import '../widgets/highlight_card.dart';
import 'book_page.dart';
import 'pageturner_settings_page.dart';
import 'practice_page.dart';
import 'reader_page.dart';

/// The open book, today's goal and small nudges.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Reading now'),
      actions: [
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const PageturnerSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: CollectionView<Book>(
      builder: (context, books) {
        final byId = {for (final b in books) b.id: b};
        final open =
            context
                .all<ReadingProgress>()
                .where((p) => p.status == ReadingStatus.reading)
                .where((p) => byId.containsKey(p.id))
                .toList()
              ..sort((a, b) => b.lastReadAt!.compareTo(a.lastReadAt!));
        final due = dueWords(context.all<Word>(), DateTime.now());
        final highlights = context
            .all<Highlight>()
            .where((h) => byId.containsKey(h.bookId))
            .toList();
        final today = DateTime.now();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (open.isEmpty)
              const _NothingOpen()
            else
              _OpenBook(book: byId[open.first.id]!, progress: open.first),
            const SizedBox(height: Gap.lg),
            const _TodayCard(),
            if (due.isNotEmpty) ...[
              const SizedBox(height: Gap.md),
              AppCard(
                onTap: () => context.push<void>(const PracticePage()),
                child: Row(
                  children: [
                    Icon(Icons.style_outlined, color: context.colors.tertiary),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Text(
                        due.length == 1
                            ? 'One word to practise: ${due.first.id}'
                            : '${due.length} words to practise: '
                                  '${due.take(2).map((w) => w.id).join(', ')}',
                        style: context.text.titleSmall,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
            if (open.length > 1) ...[
              const SectionHeader('Also open'),
              for (final progress in open.skip(1))
                _AlsoOpen(book: byId[progress.id]!, progress: progress),
            ],
            if (highlights.isNotEmpty) ...[
              const SectionHeader('From your notes'),
              // Another highlight every day, the same one all day.
              () {
                final h = highlights[today.day % highlights.length];
                return HighlightCard(highlight: h, book: byId[h.bookId]!);
              }(),
            ],
          ],
        );
      },
    ),
  );
}

class _NothingOpen extends StatelessWidget {
  const _NothingOpen();

  @override
  Widget build(BuildContext context) => AppCard(
    child: EmptyState(
      icon: Icons.auto_stories_outlined,
      title: 'No book open',
      message: 'Pick something from your library or find a new story.',
      actionLabel: 'Go to library',
      onAction: () => AppShell.goTo(context, 1),
    ),
  );
}

class _OpenBook extends StatelessWidget {
  const _OpenBook({required this.book, required this.progress});

  final Book book;
  final ReadingProgress progress;

  @override
  Widget build(BuildContext context) {
    final tint = Color(book.colorValue);
    final speed = context.speed;
    final left = minutesFor(book.wordsAfter(progress.position), speed);
    const ink = Color(0xFFF9F0DC);
    return Material(
      color: HSLColor.fromColor(tint).withLightness(.24).toColor(),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push<void>(ReaderPage(bookId: book.id)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(width: 126, child: BookCover(book)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chapter ${progress.position.chapter + 1}',
                      style: context.text.labelLarge?.copyWith(
                        color: ink.withValues(alpha: .8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.chapters[progress.position.chapter].title,
                      style: TextStyle(
                        fontFamily: PageFont.serif.family,
                        fontWeight: FontWeight.w700,
                        fontSize: 23,
                        height: 1.15,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: Gap.lg),
                    LinearProgressIndicator(
                      value: progress.fraction(book),
                      minHeight: 5,
                      color: ink,
                      backgroundColor: ink.withValues(alpha: .25),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: Gap.sm),
                    Text(
                      '${Fmt.percent(progress.fraction(book))} · '
                      '$left min left',
                      style: context.text.bodyMedium?.copyWith(color: ink),
                    ),
                    const SizedBox(height: Gap.lg),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: const Color(0xFF2B2016),
                        minimumSize: const Size(64, 42),
                      ),
                      onPressed: () =>
                          context.push<void>(ReaderPage(bookId: book.id)),
                      child: const Text('Continue'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final days = context.all<ReadingDay>();
    final goal = context.settings.dailyGoal;
    final now = DateTime.now();
    final minutes = minutesOn(days, now).floor();
    final streak = readingStreak(days, goal, now);
    return AppCard(
      onTap: () => AppShell.goTo(context, 4),
      child: Row(
        children: [
          ProgressRing(
            value: minutes / goal,
            size: 72,
            thickness: 8,
            color: context.colors.tertiary,
            child: Text('$minutes', style: context.text.titleLarge),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  minutes >= goal
                      ? 'Done for today'
                      : '${goal - minutes} min to go today',
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  streak == 0
                      ? 'Reach $goal minutes to start a streak'
                      : '$streak-day streak',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _AlsoOpen extends StatelessWidget {
  const _AlsoOpen({required this.book, required this.progress});

  final Book book;
  final ReadingProgress progress;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => context.push<void>(BookPage(bookId: book.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Row(
        children: [
          SizedBox(width: 48, child: BookCover(book)),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(book.title, style: context.text.titleMedium),
                Text(
                  '${Fmt.percent(progress.fraction(book))} · '
                  '${Fmt.ago(progress.lastReadAt!)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Open ${book.title}',
            onPressed: () => context.push<void>(ReaderPage(bookId: book.id)),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    ),
  );
}
