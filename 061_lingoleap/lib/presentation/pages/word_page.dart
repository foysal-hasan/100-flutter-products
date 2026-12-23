import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/session.dart';
import '../../domain/word.dart';
import '../cubits/study_recorder.dart';
import '../start_session.dart';
import '../study_context.dart';
import '../widgets/palette.dart';
import '../widgets/word_tile.dart';
import 'note_sheet.dart';

/// Meaning, usage and memory of one word.
class WordPage extends StatelessWidget {
  const WordPage({super.key, required this.wordId});

  final String wordId;

  void _star(BuildContext context, WordMemory memory) => saveMemory(
    context.read<CollectionCubit<WordMemory>>(),
    wordId,
    (m) => m.copyWith(starred: !memory.starred),
  );

  String _nextReview(WordMemory memory, DateTime now) {
    if (memory.stage == 0) return 'After the lesson';
    if (memory.isDue(now)) return 'Now';
    final days = memory.dueAt.dateOnly.difference(now.dateOnly).inHours / 24;
    return switch (days.round()) {
      0 => 'Today',
      1 => 'Tomorrow',
      final n => 'In $n days',
    };
  }

  @override
  Widget build(BuildContext context) {
    final word = context.read<CollectionCubit<Word>>().byId(wordId);
    if (word == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'This word is no longer in the course',
        ),
      );
    }
    final now = DateTime.now();
    final memory =
        context
            .watchAll<WordMemory>()
            .where((m) => m.id == wordId)
            .firstOrNull ??
        WordMemory(id: wordId, dueAt: now);
    final lesson = context.read<CollectionCubit<Lesson>>().byId(word.lessonId);
    final siblings = context
        .watchAll<Word>()
        .where((w) => w.lessonId == word.lessonId && w.id != wordId)
        .toList();
    final slips = context
        .watchAll<SessionRecord>()
        .expand((r) => r.mistakes)
        .where((m) => m.wordId == wordId)
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson?.title ?? 'Word'),
        actions: [
          IconButton(
            tooltip: memory.starred ? 'Remove star' : 'Star this word',
            onPressed: () => _star(context, memory),
            icon: Icon(
              memory.starred ? Icons.star_rounded : Icons.star_outline_rounded,
              color: memory.starred ? context.colors.tertiary : null,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(word.withArticle, style: context.text.displaySmall),
          const SizedBox(height: 2),
          Text(
            word.english,
            style: context.text.titleLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            color: Color.alphaBlend(
              context.colors.primary.withValues(alpha: 0.10),
              context.colors.surfaceContainerLow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word.example, style: context.text.titleMedium),
                const SizedBox(height: 4),
                Text(word.exampleEnglish, style: context.text.bodyMedium),
              ],
            ),
          ),
          if (word.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(
                  Icons.lightbulb_rounded,
                  color: context.colors.tertiary,
                  size: 22,
                ),
                Expanded(child: Text(word.note, style: context.text.bodyLarge)),
              ],
            ),
          ],
          const SectionHeader('Your memory'),
          AppCard(
            child: Column(
              spacing: 12,
              children: [
                _Fact(
                  'Strength',
                  memory.strength.label,
                  color: strengthColor(context, memory.strength),
                  trailing: StrengthBars(memory: memory),
                ),
                _Fact('Next review', _nextReview(memory, now)),
                _Fact(
                  'Answered right',
                  memory.seen == 0
                      ? 'Not practised'
                      : '${memory.correct} of ${memory.seen}',
                ),
                if (slips > 0) _Fact('Recent mistakes', '$slips'),
              ],
            ),
          ),
          SectionHeader(
            'Your note',
            actionLabel: memory.note.isEmpty ? 'Add' : 'Edit',
            onAction: () => context.sheet<void>(
              (_) => NoteSheet(wordId: wordId, initial: memory.note),
            ),
          ),
          Text(
            memory.note.isEmpty
                ? 'A memory trick or an example of your own helps words stick.'
                : memory.note,
            style: context.text.bodyLarge?.copyWith(
              color: memory.note.isEmpty
                  ? context.colors.onSurfaceVariant
                  : null,
            ),
          ),
          const SectionHeader('From the same lesson'),
          Card(
            child: Column(
              children: [for (final w in siblings) WordTile(word: w)],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: () => context.startWordPractice(word.spanish, [
            wordId,
            for (final w in siblings) w.id,
          ]),
          child: const Text('Practise this word group'),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.color, this.trailing});

  final String label;
  final String value;
  final Color? color;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      if (trailing != null) ...[trailing!, const SizedBox(width: 10)],
      Text(value, style: context.text.titleSmall?.copyWith(color: color)),
    ],
  );
}
