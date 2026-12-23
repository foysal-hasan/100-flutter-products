import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';
import '../../domain/word.dart';
import '../book_context.dart';
import '../cubits/review_cubit.dart';
import '../cubits/study_recorder.dart';
import '../widgets/editorial.dart';

/// Flashcards with spaced repetition over [words].
class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key, required this.words});

  final List<Word> words;

  @override
  Widget build(BuildContext context) => BlocProvider<ReviewCubit>(
    create: (context) => ReviewCubit(words, StudyRecorder.of(context)),
    child: BlocBuilder<ReviewCubit, ReviewState>(
      builder: (context, state) {
        final cubit = context.read<ReviewCubit>();
        return Scaffold(
          appBar: AppBar(
            leading: CloseButton(onPressed: () => context.pop<void>()),
            title: Text(
              state.isFinished ? 'Done' : '${state.queue.length} left',
            ),
            actions: [
              IconButton(
                tooltip: 'Undo last rating',
                onPressed: state.done.isEmpty ? null : cubit.undo,
                icon: const Icon(Icons.undo_rounded),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: LinearProgressIndicator(
                value: state.progress,
                minHeight: 4,
              ),
            ),
          ),
          body: state.isFinished
              ? _Finished(state: state)
              : _Card(word: state.queue.first, isRevealed: state.isRevealed),
        );
      },
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.word, required this.isRevealed});

  final Word word;
  final bool isRevealed;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReviewCubit>();
    final review = cubit.current;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: SizedBox(
              width: double.infinity,
              child: AppCard(
                padding: EdgeInsets.zero,
                onTap: isRevealed ? null : cubit.reveal,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Kicker(
                          review == null || review.streak == 0
                              ? review == null
                                    ? 'New word'
                                    : 'Learning'
                              : review.strength.label,
                        ),
                        const SizedBox(height: 10),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            word.term,
                            style: context.text.displayMedium,
                          ),
                        ),
                        if (context.settings.showPhonetic)
                          Text(
                            word.phonetic,
                            style: context.text.bodyLarge?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        if (isRevealed) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 22),
                            child: Divider(),
                          ),
                          Text(
                            word.definition,
                            textAlign: TextAlign.center,
                            style: context.text.headlineSmall,
                          ),
                          const SizedBox(height: 18),
                          PullQuote(
                            word.example,
                            highlight: findUse(word.example, word.term),
                          ),
                        ] else
                          Padding(
                            padding: const EdgeInsets.only(top: 40),
                            child: Text(
                              'Say the meaning, then tap',
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: isRevealed
              ? Row(
                  spacing: 8,
                  children: [
                    for (final r in Rating.values)
                      Expanded(
                        child: _RatingButton(
                          rating: r,
                          wait: waitLabel(nextInterval(review, r)),
                          onTap: () => cubit.rate(r),
                        ),
                      ),
                  ],
                )
              : SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: cubit.reveal,
                    child: const Text('Show meaning'),
                  ),
                ),
        ),
      ],
    );
  }
}

class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.rating,
    required this.wait,
    required this.onTap,
  });

  final Rating rating;
  final String wait;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = rating == Rating.good;
    final tone = primary ? context.colors.onPrimary : context.colors.onSurface;
    return Material(
      color: primary
          ? context.colors.primary
          : context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: primary
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 2),
          child: Column(
            children: [
              Text(
                rating.label,
                style: context.text.titleSmall?.copyWith(color: tone),
              ),
              Text(
                wait,
                maxLines: 1,
                style: context.text.labelSmall?.copyWith(
                  color: tone.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.state});

  final ReviewState state;

  @override
  Widget build(BuildContext context) {
    final forgotten = {
      for (final d in state.done)
        if (d.rating == Rating.again) d.word.term,
    };
    final words = {for (final d in state.done) d.word.id}.length;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text('$words', style: context.text.displayLarge),
            Text(
              words == 1 ? 'word reviewed' : 'words reviewed',
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 14),
            Text(
              forgotten.isEmpty
                  ? 'You remembered every one.'
                  : 'Needed a second look: ${forgotten.join(', ')}.',
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Finish'),
            ),
          ],
        ),
      ),
    );
  }
}
