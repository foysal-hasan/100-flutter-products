import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import '../widgets/buddy.dart';
import '../widgets/star_row.dart';
import 'gate_page.dart';
import 'player_form_page.dart';

/// Who is playing? Also the first screen until a child is chosen.
class PlayersPage extends StatelessWidget {
  const PlayersPage({super.key, this.isRoot = false});

  final bool isRoot;

  /// The first child is added freely, later ones by an adult.
  Future<void> _add(BuildContext context) async {
    final isFirst = context.readFamily().players.isEmpty;
    if (!isFirst && !await GatePage.ask(context)) return;
    if (context.mounted) await context.push<void>(const PlayerFormPage());
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    return Scaffold(
      appBar: isRoot ? null : AppBar(),
      body: SafeArea(
        child: CollectionView<Player>(
          empty: EmptyState(
            icon: Icons.child_care_rounded,
            title: 'Who is going to play?',
            message: 'Add your child to start. A nickname is enough.',
            actionLabel: 'Add a child',
            onAction: () => _add(context),
          ),
          builder: (context, players) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                'Who is playing?',
                textAlign: TextAlign.center,
                style: context.text.displaySmall,
              ),
              const SizedBox(height: 24),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 220,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                children: [
                  for (final p in players)
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      color: p.id == family.player?.id
                          ? context.colors.primary.withValues(alpha: 0.22)
                          : null,
                      onTap: () {
                        context.buzz();
                        context.read<FamilySettingsCubit>().choosePlayer(p.id);
                        if (!isRoot) context.pop<void>();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Buddy(p.animal, size: 104, mood: Mood.cheer),
                          const SizedBox(height: 6),
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          StarPurse(family.starsOf(p.id)),
                        ],
                      ),
                    ),
                  AppCard(
                    onTap: () => _add(context),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          size: 56,
                          color: context.colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text('Add a child', style: context.text.titleMedium),
                        Text('Grown-ups', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
