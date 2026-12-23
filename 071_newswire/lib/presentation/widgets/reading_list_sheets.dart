import 'package:newswire/core/core.dart';

import '../../domain/library.dart';
import '../reader_context.dart';

/// Creates or renames a reading list; pops with the saved list.
class ReadingListSheet extends StatefulWidget {
  const ReadingListSheet({super.key, this.existing, this.firstArticleId});

  final ReadingList? existing;
  final String? firstArticleId;

  @override
  State<ReadingListSheet> createState() => _ReadingListSheetState();
}

class _ReadingListSheetState extends State<ReadingListSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<ReadingList>();
    final existing = widget.existing;
    if (existing == null) {
      cubit.add(
        ReadingList(
          id: newId(),
          name: _name.text.trim(),
          articleIds: [?widget.firstArticleId],
          createdAt: DateTime.now(),
        ),
      );
    } else {
      cubit.update(existing.copyWith(name: _name.text.trim()));
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.existing == null ? 'New reading list' : 'Rename list',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: (value) => ReadingList.validateName(
            value,
            context.store<ReadingList>().items,
            editingId: widget.existing?.id,
          ),
          onFieldSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'For the train home',
          ),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: _save,
          child: Text(widget.existing == null ? 'Create list' : 'Save'),
        ),
      ],
    ),
  );
}

/// Chooses which lists contain an article.
class AddToListSheet extends StatelessWidget {
  const AddToListSheet({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Add to a list', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final list in context.all<ReadingList>())
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(list.name),
          subtitle: Text(
            list.articleIds.length == 1
                ? '1 story'
                : '${list.articleIds.length} stories',
          ),
          value: list.contains(articleId),
          onChanged: (_) =>
              context.store<ReadingList>().update(list.toggle(articleId)),
        ),
      const SizedBox(height: Gap.sm),
      OutlinedButton.icon(
        onPressed: () => context.sheet<void>(
          (_) => ReadingListSheet(firstArticleId: articleId),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New list'),
      ),
    ],
  );
}
