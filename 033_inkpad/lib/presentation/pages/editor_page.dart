import 'package:inkpad/core/core.dart';

import '../../domain/markup.dart';
import '../../domain/note.dart';
import '../../domain/text_editing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/format_toolbar.dart';
import '../widgets/link_picker.dart';
import '../widgets/markup_controller.dart';
import '../widgets/note_visuals.dart';

/// Writes a note. Text is saved when the page closes and when the app goes to
/// the background.
class EditorPage extends StatefulWidget {
  const EditorPage({super.key, required this.note, this.isNew = false});

  final Note note;

  /// The note is not stored yet. It is added once it has content.
  final bool isNew;

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  late final CollectionCubit<Note> _cubit = context.read();
  late final AppLifecycleListener _lifecycle;
  final _undo = UndoHistoryController();
  late Note _note = widget.note;
  late bool _stored = !widget.isNew;
  late final _title = TextEditingController(text: _note.title);
  late final _body = MarkupController(text: _note.body);
  late String _lastBody = _note.body;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _save);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _undo.dispose();
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    final before = _note;
    final next = before.edited(
      title: _title.text.trim(),
      body: _body.text.trimRight(),
      now: DateTime.now(),
    );
    _note = next;
    if (!_stored) {
      if (next.isBlank) return;
      _stored = true;
      _cubit.add(next);
      return;
    }
    if (next == before) return;
    _cubit.update(next);
    if (next.title != before.title) _renameLinks(before.title, next.title);
  }

  Future<void> _renameLinks(String from, String to) async {
    for (final note in renameLinks(_cubit.items, from, to)) {
      await _cubit.update(note);
    }
  }

  void _onBodyChanged(String text) {
    final selection = _body.selection;
    final next = continueList(_lastBody, (
      text: text,
      start: selection.start,
      end: selection.end,
    ));
    if (next != null) {
      _body.value = TextEditingValue(
        text: next.text,
        selection: TextSelection.collapsed(offset: next.start),
      );
    }
    _lastBody = _body.text;
  }

  Future<void> _insertLink() async {
    final title = await context.sheet<String>(
      (_) => LinkPicker(excludeId: _note.id),
    );
    if (title == null || !mounted) return;
    final value = _body.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    final link = '[[$title]]';
    _body.value = TextEditingValue(
      text: value.text.replaceRange(selection.start, selection.end, link),
      selection: TextSelection.collapsed(offset: selection.start + link.length),
    );
    _lastBody = _body.text;
  }

  @override
  Widget build(BuildContext context) {
    final background = _note.color.tone(context);
    final scale = context.select((PrefsCubit c) => c.state.textSize.scale);
    final body = context.text.bodyLarge!;
    const bare = InputDecoration(
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: EdgeInsets.zero,
    );
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save();
      },
      child: Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          title: _note.isJournal
              ? Text(Fmt.pattern('EEEE, d MMMM', _note.journalDay!))
              : null,
          actions: [
            ListenableBuilder(
              listenable: _body,
              builder: (context, _) => Text(
                '${_note.copyWith(body: _body.text).words} words',
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Done',
              onPressed: () => context.pop<void>(),
              icon: const Icon(Icons.check_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  if (!_note.isJournal) ...[
                    TextField(
                      controller: _title,
                      maxLines: null,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.sentences,
                      style: context.text.headlineSmall,
                      decoration: bare.copyWith(hintText: 'Title'),
                    ),
                    const SizedBox(height: Gap.md),
                  ],
                  TextField(
                    controller: _body,
                    undoController: _undo,
                    minLines: 12,
                    maxLines: null,
                    autofocus: widget.isNew,
                    onChanged: _onBodyChanged,
                    textCapitalization: TextCapitalization.sentences,
                    style: body.copyWith(
                      height: 1.6,
                      fontSize: body.fontSize! * scale,
                    ),
                    decoration: bare.copyWith(hintText: 'Start writing'),
                  ),
                ],
              ),
            ),
            FormatToolbar(
              controller: _body,
              undo: _undo,
              onInsertLink: _insertLink,
            ),
          ],
        ),
      ),
    );
  }
}
