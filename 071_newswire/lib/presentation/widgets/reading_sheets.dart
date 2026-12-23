import 'package:newswire/core/core.dart';

import '../../domain/article.dart';
import '../../domain/library.dart';
import '../cubits/preferences_cubit.dart';
import '../reader_context.dart';

extension HighlightStyle on HighlightColor {
  Color get color => switch (this) {
    HighlightColor.amber => const Color(0xFFF2B63C),
    HighlightColor.green => const Color(0xFF4FA66A),
    HighlightColor.blue => const Color(0xFF4F8FD6),
  };

  String get label => switch (this) {
    HighlightColor.amber => 'Amber',
    HighlightColor.green => 'Green',
    HighlightColor.blue => 'Blue',
  };
}

class TextStyleSheet extends StatelessWidget {
  const TextStyleSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PreferencesCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Reading style', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        SizedBox(
          height: 72,
          child: Text(
            'The quick brown fox reads the news before breakfast.',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: prefs.textSize,
              height: 1.4,
              fontFamily: prefs.serifBody
                  ? BrandFont.playfairDisplay.family
                  : null,
            ),
          ),
        ),
        Row(
          children: [
            const Text('A', style: TextStyle(fontSize: 14)),
            Expanded(
              child: Slider(
                min: ReaderPreferences.minTextSize,
                max: ReaderPreferences.maxTextSize,
                divisions: 6,
                label: '${prefs.textSize.round()}',
                value: prefs.textSize,
                onChanged: cubit.setTextSize,
              ),
            ),
            const Text('A', style: TextStyle(fontSize: 26)),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Serif body text'),
          value: prefs.serifBody,
          onChanged: cubit.setSerifBody,
        ),
      ],
    );
  }
}

/// Adds or edits the highlight on one paragraph.
class HighlightSheet extends StatefulWidget {
  const HighlightSheet({
    super.key,
    required this.article,
    required this.paragraph,
    this.existing,
  });

  final Article article;
  final int paragraph;
  final Highlight? existing;

  @override
  State<HighlightSheet> createState() => _HighlightSheetState();
}

class _HighlightSheetState extends State<HighlightSheet> {
  late final _note = TextEditingController(text: widget.existing?.note);
  late HighlightColor _color = widget.existing?.color ?? HighlightColor.amber;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final cubit = context.store<Highlight>();
    final existing = widget.existing;
    if (existing == null) {
      cubit.add(
        Highlight(
          id: newId(),
          articleId: widget.article.id,
          paragraph: widget.paragraph,
          color: _color,
          note: _note.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
    } else {
      cubit.update(existing.copyWith(color: _color, note: _note.text.trim()));
    }
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        widget.existing == null ? 'Highlight paragraph' : 'Edit highlight',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: Gap.md),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: _color.color.withValues(alpha: .2),
          border: Border(left: BorderSide(color: _color.color, width: 4)),
        ),
        child: Text(
          widget.article.paragraphs[widget.paragraph],
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(height: Gap.md),
      Row(
        spacing: Gap.md,
        children: [
          for (final color in HighlightColor.values)
            Tooltip(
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
        ],
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _note,
        minLines: 1,
        maxLines: 4,
        maxLength: 200,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Note (optional)'),
      ),
      const SizedBox(height: Gap.sm),
      Row(
        children: [
          if (widget.existing != null)
            TextButton(
              onPressed: () {
                context
                  ..pop<void>()
                  ..removeWithUndo(widget.existing!, 'Highlight removed');
              },
              child: const Text('Remove'),
            ),
          const Spacer(),
          FilledButton(
            onPressed: _save,
            child: Text(widget.existing == null ? 'Highlight' : 'Save changes'),
          ),
        ],
      ),
    ],
  );
}
