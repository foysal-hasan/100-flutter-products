import 'package:codekata/core/core.dart';

import '../../domain/kata.dart';
import '../../domain/runtime/runner.dart';
import '../dojo_context.dart';
import '../widgets/challenge_tile.dart';
import '../widgets/code_block.dart';
import 'playground_page.dart';

/// Explains a topic with a snippet and its real output.
class ConceptPage extends StatefulWidget {
  const ConceptPage({super.key, required this.conceptId});

  final String conceptId;

  @override
  State<ConceptPage> createState() => _ConceptPageState();
}

class _ConceptPageState extends State<ConceptPage> {
  late final Concept? _concept = context.read<CollectionCubit<Concept>>().byId(
    widget.conceptId,
  );
  late final RunOutput _output = runCode(_concept?.code ?? '');

  @override
  Widget build(BuildContext context) {
    final concept = _concept;
    if (concept == null) return Scaffold(appBar: AppBar());
    final dojo = context.watchDojo();
    final challenges = dojo.challenges
        .where((c) => c.topic == concept.title)
        .toList();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(concept.title, style: context.text.displaySmall),
          const SizedBox(height: 6),
          Text(
            concept.summary,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          CodeBlock(concept.code),
          const SizedBox(height: 8),
          ConsoleView(lines: _output.console, error: _output.error?.toString()),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                context.push<void>(PlaygroundPage(code: concept.code)),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Change it and run'),
          ),
          const SectionHeader('Remember'),
          for (final p in concept.points)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '>',
                    style: CodeTheme.style(16).copyWith(color: context.pass),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(p, style: context.text.bodyLarge)),
                ],
              ),
            ),
          if (challenges.isNotEmpty) ...[
            const SectionHeader('Practise it'),
            for (final c in challenges)
              ChallengeTile(challenge: c, attempt: dojo.attempts[c.id]),
          ],
        ],
      ),
    );
  }
}
