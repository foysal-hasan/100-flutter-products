import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../cubits/recorder.dart';
import '../dojo_context.dart';
import '../pages/concept_page.dart';
import 'code_block.dart';

/// Task, examples and hints that open one at a time.
class ChallengeBrief extends StatelessWidget {
  const ChallengeBrief({super.key, required this.challenge});

  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final attempt = dojo.attempts[challenge.id];
    final solved = attempt?.isSolved ?? false;
    final open = solved ? challenge.hints.length : attempt?.hintsUsed ?? 0;
    final concept = dojo.conceptFor(challenge.topic);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Row(
          spacing: 8,
          children: [
            Pill(
              challenge.difficulty.label,
              color: context.difficultyColor(challenge.difficulty),
            ),
            Pill(
              '${challenge.difficulty.points} points',
              color: context.colors.onSurfaceVariant,
            ),
            if (solved)
              Pill('Solved', icon: Icons.check_rounded, color: context.pass),
          ],
        ),
        const SizedBox(height: 14),
        Text(challenge.description, style: context.text.titleLarge),
        const SectionHeader('Examples'),
        CodeBlock(
          challenge.tests
              .where((t) => !t.isHidden)
              .map(
                (t) =>
                    '${t.call(challenge.functionName)}\n// ${t.expectedText}',
              )
              .join('\n\n'),
        ),
        const SizedBox(height: 8),
        Text(
          '${challenge.tests.where((t) => t.isHidden).length} more tests stay hidden.',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SectionHeader('Hints'),
        for (final (i, hint) in challenge.hints.take(open).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${i + 1}',
                  style: context.text.titleMedium?.copyWith(
                    color: context.pass,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(hint, style: context.text.bodyLarge)),
              ],
            ),
          ),
        if (open < challenge.hints.length)
          OutlinedButton.icon(
            onPressed: () => Recorder.of(context).takeHint(challenge),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(
              'Show hint ${open + 1} of ${challenge.hints.length}, costs a fifth',
            ),
          ),
        if (concept != null) ...[
          const SectionHeader('Read up'),
          AppCard(
            onTap: () => context.push<void>(ConceptPage(conceptId: concept.id)),
            child: Row(
              children: [
                Icon(Icons.menu_book_rounded, color: context.pass),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(concept.title, style: context.text.titleMedium),
                      Text(concept.summary, style: context.text.bodySmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
