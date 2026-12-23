import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/vocabulary.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';
import '../widgets/word_tile.dart';

/// Flash cards for due words. Forgotten words come back in the same session.
class PracticePage extends StatefulWidget {
  const PracticePage({super.key});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  late final List<String> _deck = [
    for (final w in dueWords(context.store<Word>().items, DateTime.now())) w.id,
  ];
  late final int _total = _deck.length;
  final _forgotten = <String>{};
  bool _isRevealed = false;

  void _answer(Word word, {required bool knewIt}) {
    // A word forgotten in this session stays in the first box today, even when
    // it is known the second time.
    if (!_forgotten.contains(word.id)) {
      context.store<Word>().update(
        word.reviewed(knewIt: knewIt, now: DateTime.now()),
      );
    } else if (knewIt) {
      final now = DateTime.now();
      final retry = word.reviewed(knewIt: false, now: now);
      context.store<Word>().update(retry.dueTomorrow(now));
    }
    setState(() {
      _deck.removeAt(0);
      if (!knewIt) {
        _forgotten.add(word.id);
        _deck.add(word.id);
      }
      _isRevealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Word>>();
    final word = _deck.isEmpty ? null : cubit.byId(_deck.first);
    final done = _total - _deck.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Practice')),
      body: word == null
          ? EmptyState(
              icon: Icons.emoji_events_outlined,
              title: _total == 0 ? 'Nothing due today' : 'Done for today',
              message: _total == 0
                  ? 'Words return when it is time to see them again.'
                  : '${_total - _forgotten.length} of $_total known at once.',
              actionLabel: 'Close',
              onAction: () => context.pop<void>(),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: done / _total,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(6),
                      backgroundColor: context.colors.outlineVariant,
                    ),
                    const SizedBox(height: Gap.lg),
                    Expanded(
                      child: _Card(
                        word: word,
                        isRevealed: _isRevealed,
                        onReveal: () => setState(() => _isRevealed = true),
                      ),
                    ),
                    const SizedBox(height: Gap.lg),
                    if (_isRevealed)
                      Row(
                        spacing: Gap.md,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _answer(word, knewIt: false),
                              child: const Text('Forgot'),
                            ),
                          ),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _answer(word, knewIt: true),
                              child: const Text('Knew it'),
                            ),
                          ),
                        ],
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => setState(() => _isRevealed = true),
                          child: const Text('Show meaning'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.word,
    required this.isRevealed,
    required this.onReveal,
  });

  final Word word;
  final bool isRevealed;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(word.bookId);
    return AppCard(
      onTap: isRevealed ? null : onReveal,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              BoxDots(word.box),
              const SizedBox(height: Gap.xl),
              Text(
                word.id,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: PageFont.serif.family,
                  fontWeight: FontWeight.w700,
                  fontSize: 42,
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: Gap.xl),
              Text(
                '"${word.sentence}"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: PageFont.serif.family,
                  fontSize: 17,
                  height: 1.5,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.sm),
              Text(book?.title ?? '', style: context.text.bodySmall),
              if (isRevealed) ...[
                const SizedBox(height: Gap.xl),
                const Divider(),
                const SizedBox(height: Gap.xl),
                Text(
                  word.meaning.isEmpty
                      ? 'No meaning saved yet. Add one in Notebook.'
                      : word.meaning,
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
