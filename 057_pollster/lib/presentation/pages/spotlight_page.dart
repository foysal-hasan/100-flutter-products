import 'package:pollster/core/core.dart';

import '../../domain/discover.dart';
import '../../domain/insights.dart';
import '../../domain/poll.dart';
import '../cubits/settings_cubit.dart';
import '../poll_scope.dart';
import '../widgets/spotlight_card.dart';
import 'compose_poll_page.dart';

/// Deck of open polls, one question at a time.
class SpotlightPage extends StatefulWidget {
  const SpotlightPage({super.key});

  @override
  State<SpotlightPage> createState() => _SpotlightPageState();
}

class _SpotlightPageState extends State<SpotlightPage> {
  final _pages = PageController(viewportFraction: 0.92);
  int _index = 0;

  /// Fixed on first load so cards do not jump while the user votes.
  List<String>? _deck;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<String> _deal(List<Poll> polls) {
    final now = DateTime.now();
    final hideVoted = context.read<SettingsCubit>().state.hideVoted;
    return [
      for (final p in sortPolls(polls, PollSort.trending, now))
        if (p.isOpen(now) &&
            p.authorId != context.meId &&
            !(hideVoted && p.hasVoted))
          p.id,
    ];
  }

  void _redeal() => setState(() {
    _deck = null;
    _index = 0;
  });

  void _next(int count) {
    if (_index >= count - 1) return;
    _pages.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _afterVote(int count) async {
    if (!context.read<SettingsCubit>().state.autoAdvance) return;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) _next(count);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('pollster'),
      actions: [
        IconButton(
          tooltip: 'Create poll',
          onPressed: () => context.push<void>(const ComposePollPage()),
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const ThemeToggleButton(),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: BlocListener<SettingsCubit, PollSettings>(
      listenWhen: (a, b) => a.hideVoted != b.hideVoted,
      listener: (_, _) => _redeal(),
      child: CollectionView<Poll>(
        builder: (context, _) {
          final view = context.watchPolls();
          _deck ??= _deal(view.visiblePolls.toList());
          final visible = {for (final p in view.visiblePolls) p.id: p};
          final deck = [for (final id in _deck!) ?visible[id]];
          if (deck.isEmpty) {
            return EmptyState(
              icon: Icons.done_all_rounded,
              title: 'You have answered everything',
              message: 'Ask something yourself, or look again for new polls.',
              actionLabel: 'Look again',
              onAction: _redeal,
            );
          }
          return Column(
            children: [
              _DeckHeader(
                index: _index.clamp(0, deck.length - 1),
                count: deck.length,
                streak: voterProfile(
                  view.polls,
                  DateTime.now(),
                  view.meId,
                ).streak,
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: deck.length,
                  itemBuilder: (_, i) => SpotlightCard(
                    key: ValueKey(deck[i].id),
                    poll: deck[i],
                    author: context.nameOf(view, deck[i].authorId),
                    onVoted: () => _afterVote(deck.length),
                  ),
                ),
              ),
              const SizedBox(height: Gap.lg),
            ],
          );
        },
      ),
    ),
  );
}

class _DeckHeader extends StatelessWidget {
  const _DeckHeader({
    required this.index,
    required this.count,
    required this.streak,
  });

  final int index;
  final int count;
  final int streak;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
    child: Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: (index + 1) / count,
              backgroundColor: context.colors.primary.withValues(alpha: 0.14),
            ),
          ),
        ),
        const SizedBox(width: Gap.md),
        Text('${index + 1} / $count', style: context.text.labelLarge),
        if (streak > 0) ...[
          const SizedBox(width: Gap.lg),
          const Icon(
            Icons.local_fire_department_rounded,
            size: 20,
            color: Color(0xFFEA580C),
          ),
          Text(
            '$streak',
            semanticsLabel: '$streak day streak',
            style: context.text.titleSmall,
          ),
        ],
      ],
    ),
  );
}
