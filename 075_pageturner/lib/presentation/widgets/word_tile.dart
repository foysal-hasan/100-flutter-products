import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../../domain/vocabulary.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';

/// Collected word with its learning level; opens the editor.
class WordTile extends StatelessWidget {
  const WordTile(this.word, {super.key});

  final Word word;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: () => context.sheet<void>((_) => WordSheet(word)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  word.id,
                  style: TextStyle(
                    fontFamily: PageFont.serif.family,
                    fontWeight: FontWeight.w700,
                    fontSize: 19,
                    color: context.colors.onSurface,
                  ),
                ),
                Text(
                  word.meaning.isEmpty ? 'Add a meaning' : word.meaning,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.lg),
          BoxDots(word.box),
        ],
      ),
    ),
  );
}

/// Learning level as five dots.
class BoxDots extends StatelessWidget {
  const BoxDots(this.box, {super.key});

  final int box;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Level $box of ${Word.intervals.length}',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (var i = 1; i <= Word.intervals.length; i++)
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= box
                  ? context.colors.tertiary
                  : context.colors.outlineVariant,
            ),
          ),
      ],
    ),
  );
}

/// Edits the meaning of a word, or removes it.
class WordSheet extends StatefulWidget {
  const WordSheet(this.word, {super.key});

  final Word word;

  @override
  State<WordSheet> createState() => _WordSheetState();
}

class _WordSheetState extends State<WordSheet> {
  final _form = GlobalKey<FormState>();
  late final _meaning = TextEditingController(text: widget.word.meaning);

  @override
  void dispose() {
    _meaning.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.store<Word>().update(widget.word.withMeaning(_meaning.text));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watch<CollectionCubit<Book>>().byId(
      widget.word.bookId,
    );
    final now = DateTime.now();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.word.id,
            style: TextStyle(
              fontFamily: PageFont.serif.family,
              fontWeight: FontWeight.w700,
              fontSize: 28,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            '"${widget.word.sentence}"\n${book?.title ?? ''}',
            style: context.text.bodyMedium?.copyWith(
              height: 1.45,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextFormField(
            controller: _meaning,
            minLines: 2,
            maxLines: 4,
            validator: Validators.required,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Meaning'),
          ),
          const SizedBox(height: Gap.md),
          Text(
            widget.word.isLearned
                ? 'Learned. Next look on ${Fmt.date(widget.word.dueOn)}.'
                : widget.word.isDue(now)
                ? 'Due for practice today.'
                : 'Next practice on ${Fmt.date(widget.word.dueOn)}.',
            style: context.text.bodySmall,
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(onPressed: _save, child: const Text('Save')),
          TextButton(
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(widget.word, '"${widget.word.id}" removed'),
            child: const Text('Remove word'),
          ),
        ],
      ),
    );
  }
}
