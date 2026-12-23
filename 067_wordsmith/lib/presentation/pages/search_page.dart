import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import '../book_context.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/editorial.dart';
import '../widgets/word_tile.dart';
import 'roots_page.dart';
import 'word_form_page.dart';
import 'word_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();
  String? _type;
  WordLevel? _level;
  Strength? _strength;

  bool get _filtered => _type != null || _level != null || _strength != null;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _type = null;
    _level = null;
    _strength = null;
  });

  Future<void> _openFilters() => context.sheet<void>(
    (_) => StatefulBuilder(
      builder: (context, refresh) {
        void update(VoidCallback change) {
          setState(change);
          refresh(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Filter', style: context.text.headlineSmall),
            const SizedBox(height: 18),
            const Kicker('Part of speech'),
            const SizedBox(height: 8),
            ChoiceChips<String?>(
              values: const [null, 'adjective', 'noun', 'verb'],
              selected: _type,
              labelOf: (t) => t ?? 'Any',
              onSelected: (t) => update(() => _type = t),
            ),
            const SizedBox(height: 18),
            const Kicker('Level'),
            const SizedBox(height: 8),
            ChoiceChips<WordLevel?>(
              values: const [null, ...WordLevel.values],
              selected: _level,
              labelOf: (l) => l?.label ?? 'Any',
              onSelected: (l) => update(() => _level = l),
            ),
            const SizedBox(height: 18),
            const Kicker('Your progress'),
            const SizedBox(height: 8),
            ChoiceChips<Strength?>(
              values: const [null, ...Strength.values],
              selected: _strength,
              labelOf: (s) => s?.label ?? 'Any',
              onSelected: (s) => update(() => _strength = s),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Show words'),
            ),
          ],
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final results = searchWords(book.words, _query.text)
        .where(
          (w) =>
              (_type == null || w.partOfSpeech == _type) &&
              (_level == null || w.level == _level) &&
              (_strength == null || book.strengthOf(w.id) == _strength),
        )
        .toList();
    final browsing = _query.text.trim().isEmpty && !_filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dictionary'),
        actions: [
          IconButton(
            tooltip: 'Word roots',
            onPressed: () => context.push<void>(const RootsPage()),
            icon: const Icon(Icons.account_tree_outlined),
          ),
          IconButton(
            tooltip: 'Add your own word',
            onPressed: () => context.push<void>(const WordFormPage()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _query,
                    hint: 'Word, synonym or meaning',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Filter',
                  onPressed: _openFilters,
                  icon: Badge(
                    isLabelVisible: _filtered,
                    child: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: CollectionView<Word>(
              builder: (context, _) => results.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No entries',
                      message:
                          'Try another spelling or a synonym, or add the word yourself.',
                      actionLabel: 'Clear search',
                      onAction: _clear,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: results.length + 1,
                      itemBuilder: (context, i) => i == 0
                          ? browsing
                                ? const _Recent()
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Text(
                                      '${results.length} ${results.length == 1 ? 'entry' : 'entries'}',
                                      style: context.text.bodySmall,
                                    ),
                                  )
                          : WordTile(word: results[i - 1]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Recent extends StatelessWidget {
  const _Recent();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<RecentWordsCubit>();
    final words = context.watch<CollectionCubit<Word>>();
    final recent = cubit.state.map(words.byId).nonNulls.toList();
    if (recent.isEmpty) return const SizedBox(height: 4);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Kicker('Looked up recently')),
              TextButton(onPressed: cubit.clear, child: const Text('Clear')),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in recent)
                ActionChip(
                  label: Text(w.term),
                  onPressed: () => context.push<void>(WordPage(wordId: w.id)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
