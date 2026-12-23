import 'package:daybook/core/core.dart';

import '../../domain/prompts.dart';
import '../diary_context.dart';
import '../widgets/entry_tile.dart';
import 'entry_editor_page.dart';

/// One prompt with every answer given to it over time.
class PromptPage extends StatelessWidget {
  const PromptPage({super.key, required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    final answers = answersTo(prompt, context.watchEntries());
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: () => context.push<void>(EntryEditorPage(prompt: prompt)),
          icon: const Icon(Icons.edit_rounded),
          label: Text(answers.isEmpty ? 'Answer' : 'Answer again'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(prompt, style: context.text.displaySmall),
          const SizedBox(height: 20),
          if (answers.isEmpty)
            Text(
              'You have not answered this one yet. There is no right length.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            for (final e in answers) ...[
              Text(
                Fmt.date(e.date),
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
              EntryTile(entry: e),
            ],
        ],
      ),
    );
  }
}
