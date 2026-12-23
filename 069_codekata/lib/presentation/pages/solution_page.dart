import 'package:codekata/core/core.dart';

import '../dojo_context.dart';
import '../widgets/code_block.dart';
import 'playground_page.dart';

class SolutionPage extends StatelessWidget {
  const SolutionPage({super.key, required this.challengeId});

  final String challengeId;

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final challenge = dojo.challenge(challengeId);
    if (challenge == null) return Scaffold(appBar: AppBar());
    final mine = dojo.attempts[challengeId];
    final example = challenge.tests.first.call(challenge.functionName);
    return Scaffold(
      appBar: AppBar(title: const Text('Solution')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(challenge.title, style: context.text.headlineMedium),
          const SizedBox(height: 14),
          CodeBlock(challenge.solution),
          const SectionHeader('Take away'),
          Text(challenge.lesson, style: context.text.bodyLarge),
          if (mine != null && mine.isSolved) ...[
            SectionHeader('Yours, ${Fmt.date(mine.solvedAt!)}'),
            CodeBlock(mine.code),
          ],
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => context.push<void>(
              PlaygroundPage(
                code: '${challenge.solution}\n\nconsole.log($example);',
              ),
            ),
            icon: const Icon(Icons.science_outlined),
            label: const Text('Try it in the playground'),
          ),
        ],
      ),
    );
  }
}
