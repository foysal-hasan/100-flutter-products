import 'package:lingoleap/core/core.dart';

import '../../domain/word.dart';
import '../../domain/word_query.dart';
import '../study_context.dart';
import '../widgets/counters.dart';
import '../widgets/palette.dart';
import '../widgets/word_tile.dart';

class WordsPage extends StatefulWidget {
  const WordsPage({super.key});

  @override
  State<WordsPage> createState() => _WordsPageState();
}

class _WordsPageState extends State<WordsPage> {
  final _search = TextEditingController();
  WordQuery _query = const WordQuery();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _query = WordQuery(sort: _query.sort));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.watchAll<Word>();
    final memories = context.watchAll<WordMemory>();
    final met = memories.where((m) => m.stage > 0).toList();
    final found = _query.apply(words, memories, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your words'),
        actions: [
          PopupMenuButton<WordSort>(
            tooltip: 'Sort words',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _query.sort,
            onSelected: (sort) =>
                setState(() => _query = _query.copyWith(sort: sort)),
            itemBuilder: (_) => [
              for (final sort in WordSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
          ),
          const InboxButton(),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverList.list(
              children: [
                _MemorySummary(memories: met, courseSize: words.length),
                const SizedBox(height: 12),
                SearchField(
                  controller: _search,
                  hint: 'Search Spanish or English',
                  onChanged: (text) =>
                      setState(() => _query = _query.copyWith(text: text)),
                ),
                const SizedBox(height: 10),
                ChoiceChips<WordFilter>(
                  values: WordFilter.values,
                  selected: _query.filter,
                  labelOf: (f) => f.label,
                  onSelected: (filter) =>
                      setState(() => _query = _query.copyWith(filter: filter)),
                ),
              ],
            ),
          ),
          if (found.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _query.isActive
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching words',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : EmptyState(
                      icon: Icons.translate_rounded,
                      title: 'No words yet',
                      message: 'Words appear here after your first lesson.',
                      actionLabel: 'Go to lessons',
                      onAction: () => AppShell.goTo(context, 0),
                    ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: DecoratedSliver(
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: context.colors.outlineVariant),
                ),
                sliver: SliverList.separated(
                  itemCount: found.length,
                  separatorBuilder: (_, _) =>
                      const Divider(indent: 16, endIndent: 16),
                  itemBuilder: (context, i) => Material(
                    type: MaterialType.transparency,
                    child: WordTile(word: found[i].$1, memory: found[i].$2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Learned words split by strength.
class _MemorySummary extends StatelessWidget {
  const _MemorySummary({required this.memories, required this.courseSize});

  final List<WordMemory> memories;
  final int courseSize;

  @override
  Widget build(BuildContext context) {
    final groups = [
      for (final strength in Strength.values.skip(1))
        (strength, memories.where((m) => m.strength == strength).length),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '${memories.length}',
              style: context.text.headlineSmall,
              children: [
                TextSpan(
                  text: '  of $courseSize course words',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                spacing: 2,
                children: [
                  for (final (strength, count) in groups)
                    if (count > 0)
                      Expanded(
                        flex: count,
                        child: ColoredBox(
                          color: strengthColor(context, strength),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  if (memories.isEmpty)
                    Expanded(
                      child: ColoredBox(color: context.colors.outlineVariant),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final (strength, count) in groups)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    CircleAvatar(
                      radius: 4,
                      backgroundColor: strengthColor(context, strength),
                    ),
                    Text(
                      '${strength.label} $count',
                      style: context.text.labelMedium,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
