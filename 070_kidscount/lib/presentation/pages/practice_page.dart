import 'package:kidscount/core/core.dart';

import '../../domain/level.dart';
import '../../domain/session.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/kid_bar.dart';
import 'game_page.dart';

/// Every game to pick freely, at the level the child has reached.
class PracticePage extends StatelessWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final player = family.player;
    return Scaffold(
      appBar: const KidBar(),
      body: CollectionView<Level>(
        builder: (context, levels) => GridView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 142,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          children: [
            for (final skill in Skill.values)
              if (practiceLevel(skill, levels, family.best) case final level?)
                _SkillCard(
                  skill: skill,
                  mastery: player == null
                      ? Mastery.untouched
                      : family.mastery(player.id, skill),
                  onTap: () {
                    context.buzz();
                    GamePage.open(context, level, isPractice: true);
                  },
                ),
          ],
        ),
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.skill,
    required this.mastery,
    required this.onTap,
  });

  final Skill skill;
  final Mastery mastery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: skillColor(skill),
    borderRadius: BorderRadius.circular(30),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -14,
            child: Icon(
              skillIcon(skill),
              size: 112,
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(skillIcon(skill), size: 42, color: Colors.white),
                const Spacer(),
                Text(
                  skill.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineSmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  spacing: 4,
                  children: [
                    for (var i = 1; i < Mastery.values.length; i++)
                      Container(
                        width: 22,
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          color: Colors.white.withValues(
                            alpha: mastery.index >= i ? 1 : 0.35,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
