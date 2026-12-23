import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';
import '../pages/list_form_sheet.dart';

/// Lets the reader choose which lists contain [word].
class SaveSheet extends StatelessWidget {
  const SaveSheet({super.key, required this.word});

  final Word word;

  static Future<void> show(BuildContext context, Word word) =>
      context.sheet<void>((_) => SaveSheet(word: word));

  @override
  Widget build(BuildContext context) {
    final lists = context.watch<CollectionCubit<WordList>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save "${word.term}"', style: context.text.headlineSmall),
        const SizedBox(height: 8),
        for (final list in lists)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(list.name),
            subtitle: Text('${list.wordIds.length} words'),
            value: list.wordIds.contains(word.id),
            onChanged: (_) => context.read<CollectionCubit<WordList>>().update(
              list.toggled(word.id),
            ),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.add_rounded, color: context.colors.primary),
          title: const Text('New list with this word'),
          onTap: () => ListFormSheet.show(context, wordIds: [word.id]),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => context.pop(), child: const Text('Done')),
      ],
    );
  }
}
