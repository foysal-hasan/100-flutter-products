import 'package:wordsmith/core/core.dart';

import '../../domain/word.dart';

/// Creates a list, or edits the name and description of [list].
class ListFormSheet extends StatefulWidget {
  const ListFormSheet({super.key, this.list, this.wordIds = const []});

  final WordList? list;

  /// First words of a new list.
  final List<String> wordIds;

  static Future<void> show(
    BuildContext context, {
    WordList? list,
    List<String> wordIds = const [],
  }) => context.sheet<void>((_) => ListFormSheet(list: list, wordIds: wordIds));

  @override
  State<ListFormSheet> createState() => _ListFormSheetState();
}

class _ListFormSheetState extends State<ListFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.list?.name);
  late final _description = TextEditingController(
    text: widget.list?.description,
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final name = value?.trim().toLowerCase();
    final taken = context.read<CollectionCubit<WordList>>().items.any(
      (l) => l.id != widget.list?.id && l.name.toLowerCase() == name,
    );
    return Validators.required(value) ??
        (taken ? 'You already have a list with this name' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<WordList>>();
    final list = WordList(
      id: widget.list?.id ?? newId(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      wordIds: widget.list?.wordIds ?? widget.wordIds,
    );
    widget.list == null ? cubit.add(list) : cubit.update(list);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.list == null ? 'New list' : 'Edit list',
          style: context.text.headlineSmall,
        ),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _description,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'What is it for? (optional)',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Save list')),
      ],
    ),
  );
}
