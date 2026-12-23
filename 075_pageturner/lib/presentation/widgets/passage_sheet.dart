import 'package:flutter/services.dart';
import 'package:pageturner/core/core.dart';

import '../../data/glossary.dart';
import '../../domain/annotations.dart';
import '../../domain/book.dart';
import '../../domain/text_tools.dart';
import '../../domain/vocabulary.dart';
import '../cubits/settings_cubit.dart';
import '../library_context.dart';

/// Highlights a new passage, or edits an [existing] highlight. When opened from
/// a word, also offers its definition.
class PassageSheet extends StatefulWidget {
  const PassageSheet({
    super.key,
    required this.book,
    this.chapter = 0,
    this.range = (0, 0),
    this.word = '',
    this.existing,
  });

  final Book book;
  final int chapter;
  final (int, int) range;
  final String word;
  final Highlight? existing;

  @override
  State<PassageSheet> createState() => _PassageSheetState();
}

class _PassageSheetState extends State<PassageSheet> {
  late final _note = TextEditingController(text: widget.existing?.note);
  late HighlightColor _color = widget.existing?.color ?? HighlightColor.amber;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String get _quote =>
      widget.existing?.quoteFrom(widget.book) ??
      widget.book.chapters[widget.chapter].text.substring(
        widget.range.$1,
        widget.range.$2,
      );

  void _save() {
    final cubit = context.store<Highlight>();
    final existing = widget.existing;
    if (existing != null) {
      cubit.update(existing.copyWith(color: _color, note: _note.text.trim()));
    } else {
      cubit.add(
        Highlight(
          id: newId(),
          bookId: widget.book.id,
          chapter: widget.chapter,
          start: widget.range.$1,
          end: widget.range.$2,
          color: _color,
          note: _note.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
    }
    context.pop<void>();
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(
        text: '$_quote\n${widget.book.author}, ${widget.book.title}',
      ),
    );
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast('Quote copied');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.word.length > 2)
        _Definition(book: widget.book, word: widget.word, sentence: _quote),
      Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
        decoration: BoxDecoration(
          color: _color.color.withValues(alpha: .2),
          border: Border(left: BorderSide(color: _color.color, width: 4)),
        ),
        child: Text(
          _quote,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: PageFont.serif.family,
            fontSize: 16,
            height: 1.45,
          ),
        ),
      ),
      const SizedBox(height: Gap.lg),
      Row(
        children: [
          for (final color in HighlightColor.values)
            Padding(
              padding: const EdgeInsets.only(right: Gap.md),
              child: Tooltip(
                message: color.label,
                child: InkResponse(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: color.color,
                    child: color == _color
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
              ),
            ),
          const Spacer(),
          IconButton(
            tooltip: 'Copy quote',
            onPressed: _copy,
            icon: const Icon(Icons.copy_rounded),
          ),
          if (widget.existing != null)
            IconButton(
              tooltip: 'Remove highlight',
              onPressed: () => context
                ..pop<void>()
                ..removeWithUndo(widget.existing!, 'Highlight removed'),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _note,
        minLines: 1,
        maxLines: 4,
        maxLength: 240,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Note (optional)'),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(
        onPressed: _save,
        child: Text(widget.existing == null ? 'Highlight' : 'Save changes'),
      ),
    ],
  );
}

class _Definition extends StatefulWidget {
  const _Definition({
    required this.book,
    required this.word,
    required this.sentence,
  });

  final Book book;
  final String word;
  final String sentence;

  @override
  State<_Definition> createState() => _DefinitionState();
}

class _DefinitionState extends State<_Definition> {
  void _collect(String meaning) {
    context.store<Word>().add(
      Word(
        id: widget.word,
        meaning: meaning,
        bookId: widget.book.id,
        sentence: widget.sentence,
        dueOn: DateTime.now(),
        addedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CollectionCubit<Word>>().byId(widget.word);
    final meaning = saved?.meaning ?? defineWord(widget.word, glossary);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.word,
                  style: TextStyle(
                    fontFamily: PageFont.serif.family,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    color: context.colors.onSurface,
                  ),
                ),
                Text(
                  meaning == null || meaning.isEmpty
                      ? 'Not in the built-in dictionary. Save it and add your '
                            'own meaning in Notebook.'
                      : meaning,
                ),
              ],
            ),
          ),
          const SizedBox(width: Gap.sm),
          saved == null
              ? IconButton.filledTonal(
                  tooltip: 'Save word',
                  onPressed: () => _collect(meaning ?? ''),
                  icon: const Icon(Icons.add_rounded),
                )
              : Pill('Saved', color: context.colors.tertiary),
        ],
      ),
    );
  }
}
