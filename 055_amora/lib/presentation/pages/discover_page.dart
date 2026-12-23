import 'package:amora/core/core.dart';

import '../../domain/deck.dart';
import '../cubits/amora_settings_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/like_flow.dart';
import '../widgets/lookups.dart';
import '../widgets/people_view.dart';
import '../widgets/swipe_card.dart';
import 'filters_page.dart';
import 'profile_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.watchMe();
    final preferences = context.select(
      (AmoraSettingsCubit c) => c.state.preferences,
    );
    final safety = context.watch<SafetyCubit>();
    final canUndo = context.select((PeopleCubit c) => c.canUndo);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'amora',
          style: context.text.headlineSmall?.copyWith(
            color: context.colors.primary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Undo last pass',
            onPressed: canUndo ? context.read<PeopleCubit>().undoPass : null,
            icon: const Icon(Icons.replay_rounded),
          ),
          IconButton(
            tooltip: 'Filters',
            onPressed: () => context.push<void>(const FiltersPage()),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PeopleView(
        builder: (context, all) {
          if (me.isPaused) {
            return EmptyState(
              icon: Icons.pause_circle_outline_rounded,
              title: 'You are taking a break',
              message:
                  'New people do not see you and you do not see them. Your '
                  'matches are still there.',
              actionLabel: 'Come back',
              onAction: () =>
                  context.read<OwnCubit>().update(me.copyWith(isPaused: false)),
            );
          }
          final people = context.read<PeopleCubit>();
          final deck = deckFor(
            all,
            preferences,
            me,
            isBlocked: safety.isBlocked,
          );
          if (deck.isEmpty) {
            return _NobodyLeft(
              hasPassed: all.any((p) => p.decision.name == 'passed'),
            );
          }
          final top = deck.first;
          final left = likesLeft(all, DateTime.now());
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (deck.length > 1)
                        ExcludeSemantics(
                          child: IgnorePointer(
                            child: Transform.scale(
                              scale: 0.94,
                              child: ProfileCard(deck[1], onTap: () {}),
                            ),
                          ),
                        ),
                      SwipeCard(
                        key: ValueKey(top.id),
                        onLike: () => likePerson(context, top),
                        onPass: () => people.pass(top.id),
                        child: ProfileCard(
                          top,
                          onTap: () =>
                              context.push<void>(ProfilePage(id: top.id)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        left == 1 ? '1 like left' : '$left likes left',
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      tooltip: 'Pass',
                      iconSize: 30,
                      padding: const EdgeInsets.all(14),
                      onPressed: () => people.pass(top.id),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    const SizedBox(width: 20),
                    IconButton.filled(
                      tooltip: 'Like',
                      iconSize: 30,
                      padding: const EdgeInsets.all(14),
                      onPressed: () => likePerson(context, top),
                      icon: const Icon(Icons.favorite_rounded),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              context.push<void>(ProfilePage(id: top.id)),
                          child: const Text('Read more'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NobodyLeft extends StatelessWidget {
  const _NobodyLeft({required this.hasPassed});

  final bool hasPassed;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: EmptyState(
          icon: Icons.favorite_border_rounded,
          title: 'That is everyone for now',
          message: 'Widen your filters, or give someone a second look.',
          actionLabel: 'Change filters',
          onAction: () => context.push<void>(const FiltersPage()),
        ),
      ),
      if (hasPassed)
        TextButton(
          onPressed: context.read<PeopleCubit>().revisitPassed,
          child: const Text('See people I passed'),
        ),
    ],
  );
}
