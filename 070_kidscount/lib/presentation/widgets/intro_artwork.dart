import 'package:kidscount/core/core.dart';

import '../../domain/player.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import 'buddy.dart';
import 'star_row.dart';
import 'world_painter.dart';

/// Onboarding illustration: friends in the meadow.
class FriendsArtwork extends StatelessWidget {
  const FriendsArtwork({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(32),
    child: CustomPaint(
      painter: const WorldPainter(world: World.meadow),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight;
          return Stack(
            children: [
              for (final (animal, x, y, size) in const [
                (Animal.lion, 0.5, 0.36, 0.42),
                (Animal.frog, 0.2, 0.58, 0.32),
                (Animal.panda, 0.8, 0.57, 0.34),
                (Animal.fox, 0.5, 0.74, 0.46),
              ])
                Positioned(
                  left: x * w - size * w / 2,
                  top: y * h - size * w / 2,
                  child: Buddy(animal, size: size * w, mood: Mood.cheer),
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// Onboarding illustration: what parents see.
class ReportArtwork extends StatelessWidget {
  const ReportArtwork({super.key});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Play.purple.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(32),
    ),
    padding: const EdgeInsets.all(22),
    alignment: Alignment.center,
    child: FittedBox(
      child: SizedBox(
        width: 300,
        child: Column(
          children: [
            for (final (skill, stars) in const [
              (Skill.counting, 3),
              (Skill.shapes, 3),
              (Skill.adding, 2),
              (Skill.sequence, 1),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: skillColor(skill),
                        child: Icon(
                          skillIcon(skill),
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          skill.label,
                          style: context.text.titleMedium,
                        ),
                      ),
                      StarRow(stars, size: 24),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
