import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../../domain/story.dart';
import '../cubits/draft_cubit.dart';
import '../diary_context.dart';
import '../widgets/format_bar.dart';
import '../widgets/journal_picker.dart';
import '../widgets/mood_picker.dart';
import '../widgets/tag_field.dart';

/// Writes a new entry or edits [entry]. A new entry is kept as a draft while
/// typing; leaving a changed old entry asks first.
class EntryEditorPage extends StatefulWidget {
  const EntryEditorPage({
    super.key,
    this.entry,
    this.draft,
    this.prompt = '',
    this.journalId,
    this.day,
  });

  final DiaryEntry? entry;
  final DiaryEntry? draft;
  final String prompt;
  final String? journalId;

  /// Day of a new entry. Today when null.
  final DateTime? day;

  @override
  State<EntryEditorPage> createState() => _EntryEditorPageState();
}

class _EntryEditorPageState extends State<EntryEditorPage> {
  late final DiaryEntry? _source = widget.entry ?? widget.draft;
  late final _title = TextEditingController(text: _source?.title);
  late final _body = TextEditingController(text: _source?.body);
  late final _place = TextEditingController(text: _source?.place);
  late final String _prompt = _source?.prompt ?? widget.prompt;
  late DateTime _date = _source?.date ?? _startDate();
  late Mood? _mood = _source?.mood;
  late List<String> _tags = [...?_source?.tags];
  late String _journalId =
      _source?.journalId ??
      widget.journalId ??
      context.read<CollectionCubit<Journal>>().items.firstOrNull?.id ??
      '';
  late final DraftCubit _drafts = context.read<DraftCubit>();
  bool _saved = false;
  String? _error;

  bool get _isNew => widget.entry == null;

  DateTime _startDate() {
    final now = DateTime.now();
    final day = widget.day ?? now;
    return DateTime(day.year, day.month, day.day, now.hour, now.minute);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _place.dispose();
    super.dispose();
  }

  DiaryEntry _build() => DiaryEntry(
    id: widget.entry?.id ?? '',
    date: _date,
    title: _title.text.trim(),
    body: _body.text.trim(),
    prompt: _prompt,
    journalId: _journalId,
    mood: _mood,
    tags: _tags,
    place: _place.text.trim(),
    favourite: widget.entry?.favourite ?? false,
  );

  void _changed([VoidCallback? change]) {
    setState(() {
      change?.call();
      _error = null;
    });
    if (_isNew) _drafts.save(_build());
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    _changed(
      () => _date = DateTime(
        date.year,
        date.month,
        date.day,
        _date.hour,
        _date.minute,
      ),
    );
  }

  /// Entries need a text; a missing title becomes the first words.
  void _save() {
    var entry = _build();
    if (entry.body.isEmpty) {
      setState(() => _error = 'Write something first');
      return;
    }
    if (entry.title.isEmpty) {
      final words = plainStory(entry.body).split(RegExp(r'\s+'));
      _title.text = words.take(5).join(' ');
      entry = _build();
    }
    final cubit = context.read<CollectionCubit<DiaryEntry>>();
    if (_isNew) {
      cubit.add(entry.copyWith(id: newId()));
      _drafts.clear();
    } else {
      cubit.update(entry);
    }
    setState(() => _saved = true);
    Navigator.of(context).pop();
  }

  void _format(String mark) {
    final text = _body.text;
    final selection = _body.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final (next, cursor) = applyMark(text, start, end, mark);
    _body.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor),
    );
    _changed();
  }

  Future<void> _confirmLeave() async {
    final leave = await context.confirm(
      title: 'Discard changes?',
      message: 'The entry stays as it was.',
      action: 'Discard',
    );
    if (!leave || !mounted) return;
    setState(() => _saved = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final words = countWords(_body.text);
    return PopScope(
      canPop: _isNew || _saved || _build() == widget.entry,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event_rounded),
            label: Text(Fmt.date(_date)),
          ),
          actions: [
            TextButton(onPressed: _save, child: const Text('Save')),
            const SizedBox(width: 8),
          ],
        ),
        bottomNavigationBar: FormatBar(
          words: words,
          goal: context.prefs.dailyWords,
          onMark: _format,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (_prompt.isNotEmpty) ...[
              Text(
                _prompt,
                style: context.text.headlineSmall?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              const SizedBox(height: 14),
            ],
            JournalPicker(
              selected: _journalId,
              onSelected: (id) => _changed(() => _journalId = id!),
            ),
            const SizedBox(height: 14),
            TextField(
              key: const ValueKey('title'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              style: context.text.titleLarge,
              onChanged: (_) => _changed(),
              decoration: const InputDecoration(hintText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('body'),
              controller: _body,
              minLines: 8,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => _changed(),
              style: context.text.bodyLarge?.copyWith(height: 1.7),
              decoration: InputDecoration(
                hintText: 'Dear diary...',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 18),
            Text('How was it?', style: context.text.titleSmall),
            const SizedBox(height: 6),
            MoodPicker(
              selected: _mood,
              onSelected: (m) => _changed(() => _mood = m),
            ),
            const SizedBox(height: 14),
            TagField(
              tags: _tags,
              onChanged: (tags) => _changed(() => _tags = tags),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _place,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => _changed(),
              decoration: const InputDecoration(
                hintText: 'Where were you?',
                prefixIcon: Icon(Icons.place_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
