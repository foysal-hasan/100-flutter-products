import 'package:threadly/core/core.dart';

import '../../domain/ballot.dart';
import '../../domain/library.dart';
import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';
import '../cubits/reading_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/ballot_editor.dart';
import '../widgets/compose_part.dart';
import '../widgets/lookups.dart';
import '../widgets/note_menu.dart';
import '../widgets/quote_card.dart';

/// Writes a note, a thread, a reply or a quote; or edits a published note.
class ComposePage extends StatefulWidget {
  const ComposePage({
    super.key,
    this.replyTo,
    this.quote,
    this.editing,
    this.draft,
  });

  final Note? replyTo;
  final Note? quote;
  final Note? editing;
  final Draft? draft;

  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  late final _parts = [
    for (final text in widget.draft?.parts ?? [widget.editing?.body ?? ''])
      TextEditingController(text: text),
  ];
  final _warning = TextEditingController();
  late var _rule = context.read<ReadingCubit>().state.replyRule;
  BallotDraft? _ballot;
  bool _hasWarning = false;
  bool _isDone = false;

  bool get _isEdit => widget.editing != null;
  String? get _replyToId => widget.replyTo?.id ?? widget.draft?.replyToId;
  String? get _quoteId => widget.quote?.id ?? widget.draft?.quoteId;
  bool get _isDirty =>
      _parts.any((p) => p.text.trim().isNotEmpty) &&
      _parts.first.text != widget.editing?.body;

  @override
  void dispose() {
    for (final part in _parts) {
      part.dispose();
    }
    _warning.dispose();
    _ballot?.dispose();
    super.dispose();
  }

  bool get _canPost => _parts.every((p) => canPublish(p.text));

  void _addPart() => setState(() => _parts.add(TextEditingController()));

  void _removePart(int index) {
    final removed = _parts[index];
    setState(() => _parts.removeAt(index));
    // The field still holds the controller until this frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  void _close() {
    setState(() => _isDone = true);
    context.pop();
  }

  Future<void> _post() async {
    final cubit = context.read<NotesCubit>();
    if (widget.editing case final note?) {
      cubit.edit(note.id, _parts.first.text);
      _close();
      return;
    }
    final options = _ballot?.labels;
    final problem = options == null ? null : validateBallot(options);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final drafts = context.read<CollectionCubit<Draft>>();
    final posting = cubit.publish(
      [for (final part in _parts) part.text],
      replyToId: _replyToId,
      quoteId: _quoteId,
      replyRule: _rule,
      warning: _hasWarning ? _warning.text : '',
      ballot: options == null
          ? null
          : Ballot(
              options: [
                for (final label in options)
                  if (label.isNotEmpty) BallotOption(label),
              ],
              closesAt: DateTime.now().add(_ballot!.length),
            ),
    );
    if (widget.draft case final draft?) drafts.remove(draft.id);
    _close();
    final notes = await posting;
    showUndo(
      messenger,
      notes.length == 1 ? 'Posted' : 'Thread of ${notes.length} posted',
      () => cubit.removeAll(notes),
    );
  }

  void _saveDraft() {
    final drafts = context.read<CollectionCubit<Draft>>();
    final draft = Draft(
      id: widget.draft?.id ?? newId(),
      parts: [for (final part in _parts) part.text.trim()],
      savedAt: DateTime.now(),
      replyToId: _replyToId,
      quoteId: _quoteId,
    );
    widget.draft == null ? drafts.add(draft) : drafts.update(draft);
    context.toast('Draft saved');
  }

  Future<void> _leave() async {
    final keep = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(_isEdit ? 'Discard changes?' : 'Save as draft?'),
        actions: [
          TextButton(
            onPressed: () => dialog.pop(false),
            child: const Text('Discard'),
          ),
          TextButton(
            onPressed: () => dialog.pop(true),
            child: Text(_isEdit ? 'Keep editing' : 'Save draft'),
          ),
        ],
      ),
    );
    if (keep == null || !mounted || (keep && _isEdit)) return;
    if (keep) _saveDraft();
    _close();
  }

  Future<void> _pickRule() async {
    final rule = await pickReplyRule(context, _rule);
    if (rule != null) setState(() => _rule = rule);
  }

  @override
  Widget build(BuildContext context) {
    final parent = _replyToId == null
        ? null
        : context.read<NotesCubit>().byId(_replyToId!);
    return ListenableBuilder(
      listenable: Listenable.merge(_parts),
      builder: (_, page) => PopScope(
        canPop: _isDone || !_isDirty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave();
        },
        child: page!,
      ),
      child: Scaffold(
        appBar: AppBar(
          leading: const CloseButton(),
          title: Text(
            _isEdit
                ? 'Edit note'
                : parent != null
                ? 'Reply'
                : _quoteId != null
                ? 'Quote'
                : 'New note',
          ),
          actions: [
            ListenableBuilder(
              listenable: Listenable.merge(_parts),
              builder: (_, _) => FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 38)),
                onPressed: _canPost ? _post : null,
                child: Text(
                  _isEdit
                      ? 'Save'
                      : _parts.length > 1
                      ? 'Post all'
                      : 'Post',
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  if (parent != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Text(
                        '@${context.handleOf(parent.authorId)}: ${parent.body}',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (_hasWarning)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: TextField(
                        controller: _warning,
                        maxLength: 60,
                        decoration: const InputDecoration(
                          labelText: 'Cover text',
                          hintText: 'Spoilers for chapter nine',
                          counterText: '',
                        ),
                      ),
                    ),
                  for (final (i, part) in _parts.indexed)
                    ComposePart(
                      key: ObjectKey(part),
                      controller: part,
                      index: i,
                      isLast: i == _parts.length - 1,
                      onRemove: _parts.length > 1 ? () => _removePart(i) : null,
                    ),
                  if (_ballot case final ballot?)
                    BallotEditor(
                      draft: ballot,
                      onRemove: () => setState(() {
                        _ballot = null;
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => ballot.dispose(),
                        );
                      }),
                    ),
                  if (_quoteId case final id?) QuoteCard(id),
                ],
              ),
            ),
            if (!_isEdit)
              ComposeToolbar(
                rule: _rule,
                hasBallot: _ballot != null,
                hasWarning: _hasWarning,
                canAddPart: _parts.length < Note.maxParts,
                onAddPart: _addPart,
                onPickRule: _pickRule,
                onToggleWarning: () =>
                    setState(() => _hasWarning = !_hasWarning),
                onAddBallot: () => setState(() => _ballot = BallotDraft()),
              ),
          ],
        ),
      ),
    );
  }
}
