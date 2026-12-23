import 'package:calmspace/core/core.dart';

import '../../domain/practice.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';

/// Writes a new entry or edits an old one.
class JournalEntryPage extends StatefulWidget {
  const JournalEntryPage({super.key, required this.prompt, this.entry});

  final String prompt;
  final JournalEntry? entry;

  @override
  State<JournalEntryPage> createState() => _JournalEntryPageState();
}

class _JournalEntryPageState extends State<JournalEntryPage> {
  late final _text = TextEditingController(text: widget.entry?.text);
  late String _prompt = widget.prompt;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _anotherPrompt() => setState(() {
    const all = JournalEntry.prompts;
    _prompt = all[(all.indexOf(_prompt) + 1) % all.length];
  });

  void _save() {
    final journal = context.read<CollectionCubit<JournalEntry>>();
    final entry = JournalEntry(
      id: widget.entry?.id ?? newId(),
      date: widget.entry?.date ?? DateTime.now(),
      prompt: _prompt,
      text: _text.text.trim(),
      sittingId: widget.entry?.sittingId,
    );
    widget.entry == null ? journal.add(entry) : journal.update(entry);
    context.pop<void>();
  }

  void _delete() {
    final entry = widget.entry!;
    final journal = context.read<CollectionCubit<JournalEntry>>()
      ..remove(entry.id);
    context
      ..pop<void>()
      ..undoToast('Entry deleted', () => journal.add(entry));
  }

  Future<void> _leave() async {
    final discard = await context.confirm(
      title: 'Discard changes?',
      action: 'Discard',
    );
    if (discard && mounted) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final sitting = widget.entry?.sittingId == null
        ? null
        : context.watch<CollectionCubit<Sitting>>().byId(
            widget.entry!.sittingId!,
          );
    return ListenableBuilder(
      listenable: _text,
      builder: (context, _) {
        final text = _text.text.trim();
        final changed = text != (widget.entry?.text ?? '');
        return PopScope(
          canPop: !changed,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _leave();
          },
          child: Scaffold(
            appBar: AppBar(
              actions: [
                if (widget.entry == null)
                  IconButton(
                    tooltip: 'Another question',
                    onPressed: _anotherPrompt,
                    icon: const Icon(Icons.shuffle_rounded),
                  )
                else
                  IconButton(
                    tooltip: 'Delete entry',
                    onPressed: _delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                TextButton(
                  onPressed: changed && text.isNotEmpty ? _save : null,
                  child: const Text('Save'),
                ),
                const SizedBox(width: Gap.sm),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                Text(
                  Fmt.pattern(
                    'EEEE d MMMM',
                    widget.entry?.date ?? DateTime.now(),
                  ),
                  style: context.text.labelLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                Text(_prompt, style: context.text.headlineMedium),
                if (sitting != null) ...[
                  const SizedBox(height: Gap.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Pill(
                      'After ${sitting.title}',
                      icon: Icons.spa_outlined,
                    ),
                  ),
                ],
                const SizedBox(height: Gap.lg),
                TextField(
                  controller: _text,
                  autofocus: widget.entry == null,
                  minLines: 10,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.text.bodyLarge?.copyWith(height: 1.6),
                  decoration: const InputDecoration(hintText: 'Start anywhere'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
