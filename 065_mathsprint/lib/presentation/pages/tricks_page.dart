import 'package:mathsprint/core/core.dart';

import '../../domain/skill.dart';
import '../../domain/trick.dart';
import '../widgets/player_button.dart';
import '../widgets/style.dart';
import 'trick_page.dart';

/// Mental-maths techniques, filtered by skill.
class TricksPage extends StatefulWidget {
  const TricksPage({super.key});

  @override
  State<TricksPage> createState() => _TricksPageState();
}

class _TricksPageState extends State<TricksPage> {
  Skill? _skill;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Tricks'),
      actions: const [PlayerButton()],
    ),
    body: CollectionView<Trick>(
      builder: (context, all) {
        final skills = {for (final t in all) t.skill};
        final tricks = all.where((t) => _skill == null || t.skill == _skill);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              'Fast calculators rarely calculate more. They take shortcuts.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            ChoiceChips<Skill?>(
              values: [null, ...skills],
              selected: _skill,
              labelOf: (s) => s?.label ?? 'All',
              onSelected: (s) => setState(() => _skill = s),
            ),
            const SizedBox(height: 14),
            for (final trick in tricks)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => context.push<void>(TrickPage(trick: trick)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      SkillBadge(trick.skill),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(trick.title, style: context.text.titleMedium),
                            Text(
                              trick.summary,
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
