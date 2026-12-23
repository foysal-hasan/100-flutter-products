import 'package:daybook/core/core.dart';

import '../../domain/prompts.dart';
import '../diary_context.dart';
import 'prompt_page.dart';

class PromptsPage extends StatefulWidget {
  const PromptsPage({super.key});

  @override
  State<PromptsPage> createState() => _PromptsPageState();
}

class _PromptsPageState extends State<PromptsPage> {
  PromptTopic _topic = PromptTopic.today;

  void _remove(CustomPrompt prompt) {
    final cubit = context.read<CollectionCubit<CustomPrompt>>()
      ..remove(prompt.id);
    context.undoable('Prompt removed', () => cubit.add(prompt));
  }

  @override
  Widget build(BuildContext context) {
    final own = context.watch<CollectionCubit<CustomPrompt>>().state.items;
    final entries = context.watchEntries();
    final prompts = _topic == PromptTopic.own
        ? [for (final p in own) p.text]
        : promptLibrary[_topic]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Prompts')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'prompt',
        onPressed: () async {
          await context.sheet<void>((_) => const _PromptForm());
          if (mounted) setState(() => _topic = PromptTopic.own);
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Your own'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<PromptTopic>(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            values: PromptTopic.values,
            selected: _topic,
            labelOf: (t) => t.label,
            onSelected: (t) => setState(() => _topic = t),
          ),
          Expanded(
            child: prompts.isEmpty
                ? const EmptyState(
                    icon: Icons.question_mark_rounded,
                    title: 'No prompts of your own',
                    message: 'Ask yourself something nobody else would.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                    itemCount: prompts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final answers = answersTo(prompts[i], entries).length;
                      return AppCard(
                        onTap: () =>
                            context.push<void>(PromptPage(prompt: prompts[i])),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 6,
                                children: [
                                  Text(
                                    prompts[i],
                                    style: context.text.titleLarge?.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                                  Text(
                                    answers == 0
                                        ? 'Not answered yet'
                                        : 'Answered ${countLabel(answers, 'time')}',
                                    style: context.text.bodySmall?.copyWith(
                                      color: answers == 0
                                          ? context.colors.onSurfaceVariant
                                          : context.colors.tertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_topic == PromptTopic.own)
                              IconButton(
                                tooltip: 'Remove prompt',
                                onPressed: () => _remove(own[i]),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PromptForm extends StatefulWidget {
  const _PromptForm();

  @override
  State<_PromptForm> createState() => _PromptFormState();
}

class _PromptFormState extends State<_PromptForm> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    context.read<CollectionCubit<CustomPrompt>>().add(
      CustomPrompt(id: newId(), text: _text.text.trim()),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Your own prompt', style: context.text.titleLarge),
      TextField(
        controller: _text,
        maxLength: 90,
        maxLines: 2,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'What do I want to remember about today?',
        ),
      ),
      FilledButton(
        onPressed: _text.text.trim().isEmpty ? null : _save,
        child: const Text('Save prompt'),
      ),
    ],
  );
}
