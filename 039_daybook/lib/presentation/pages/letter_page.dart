import 'package:daybook/core/core.dart';

import '../../domain/letter.dart';
import '../diary_context.dart';
import '../widgets/story_view.dart';
import 'entry_editor_page.dart';

/// An opened letter.
class LetterPage extends StatelessWidget {
  const LetterPage({super.key, required this.letterId});

  final String letterId;

  void _delete(BuildContext context, Letter letter) {
    final cubit = context.read<CollectionCubit<Letter>>()..remove(letter.id);
    context
      ..undoable('Letter deleted', () => cubit.add(letter))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final letter = context.watch<CollectionCubit<Letter>>().byId(letterId);
    if (letter == null) return Scaffold(appBar: AppBar());
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Delete letter',
            onPressed: () => _delete(context, letter),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Written ${longDate(letter.writtenAt)}',
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Text(letter.title, style: context.text.headlineMedium),
                const Divider(height: 36),
                StoryView(letter.body),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => context.push<void>(
              EntryEditorPage(prompt: 'My answer to "${letter.title}"'),
            ),
            icon: const Icon(Icons.reply_rounded),
            label: const Text('Answer in your diary'),
          ),
        ],
      ),
    );
  }
}
