import 'package:inkpad/core/core.dart';

import '../../domain/text_editing.dart';

/// Formatting buttons above the keyboard, acting on [controller].
class FormatToolbar extends StatelessWidget {
  const FormatToolbar({
    super.key,
    required this.controller,
    required this.undo,
    required this.onInsertLink,
  });

  final TextEditingController controller;
  final UndoHistoryController undo;
  final VoidCallback onInsertLink;

  void _apply(TextEdit Function(TextEdit edit) change) {
    final value = controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final next = change((
      text: value.text,
      start: selection.start,
      end: selection.end,
    ));
    controller.value = TextEditingValue(
      text: next.text,
      selection: TextSelection(baseOffset: next.start, extentOffset: next.end),
    );
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLowest,
      border: Border(top: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            for (final (tooltip, icon, change)
                in <(String, IconData, TextEdit Function(TextEdit))>[
                  (
                    'Checklist',
                    Icons.checklist_rounded,
                    (e) => toggleLinePrefix(e, '- [ ] '),
                  ),
                  (
                    'Heading',
                    Icons.title_rounded,
                    (e) => toggleLinePrefix(e, '## '),
                  ),
                  (
                    'Bold',
                    Icons.format_bold_rounded,
                    (e) => wrapSelection(e, '**'),
                  ),
                  (
                    'Italic',
                    Icons.format_italic_rounded,
                    (e) => wrapSelection(e, '*'),
                  ),
                  (
                    'Bulleted list',
                    Icons.format_list_bulleted_rounded,
                    (e) => toggleLinePrefix(e, '- '),
                  ),
                  (
                    'Quote',
                    Icons.format_quote_rounded,
                    (e) => toggleLinePrefix(e, '> '),
                  ),
                ])
              IconButton(
                tooltip: tooltip,
                onPressed: () => _apply(change),
                icon: Icon(icon),
              ),
            IconButton(
              tooltip: 'Link a note',
              onPressed: onInsertLink,
              icon: const Icon(Icons.add_link_rounded),
            ),
            ValueListenableBuilder<UndoHistoryValue>(
              valueListenable: undo,
              builder: (context, history, _) => Row(
                children: [
                  IconButton(
                    tooltip: 'Undo typing',
                    onPressed: history.canUndo ? undo.undo : null,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: 'Redo typing',
                    onPressed: history.canRedo ? undo.redo : null,
                    icon: const Icon(Icons.redo_rounded),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
