import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/comic_cover.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';

/// Adds a copy of [issue], or edits [copy].
class CopyFormPage extends StatefulWidget {
  const CopyFormPage({super.key, required this.issue, this.copy});

  final IssueRef issue;
  final Copy? copy;

  @override
  State<CopyFormPage> createState() => _CopyFormPageState();
}

class _CopyFormPageState extends State<CopyFormPage> {
  final _form = GlobalKey<FormState>();
  late final _paid = TextEditingController(
    text: widget.copy == null
        ? null
        : (widget.copy!.paidCents / 100).toStringAsFixed(2),
  );
  late final _notes = TextEditingController(text: widget.copy?.notes);
  late Grade _grade =
      widget.copy?.grade ?? context.read<ReaderPrefsCubit>().state.defaultGrade;
  late String _variant = widget.copy?.variant ?? Copy.variants.first;
  late String? _boxId = widget.copy?.boxId;
  late bool _isSigned = widget.copy?.isSigned ?? false;
  late DateTime _acquired = widget.copy?.acquired ?? DateTime.now();

  @override
  void dispose() {
    _paid.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _acquired,
      firstDate: DateTime(1960),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _acquired = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final copy = Copy(
      id: widget.copy?.id ?? newId(),
      ref: widget.issue,
      grade: _grade,
      paidCents: (double.parse(_paid.text.trim().replaceAll(',', '')) * 100)
          .round(),
      acquired: _acquired,
      boxId: _boxId,
      variant: _variant,
      isSigned: _isSigned,
      notes: _notes.text.trim(),
    );
    final actions = LibraryActions.of(context);
    widget.copy == null ? actions.addCopy(copy) : actions.updateCopy(copy);
    context
      ..pop<void>()
      ..toast(widget.copy == null ? 'Added to your longbox' : 'Copy updated');
  }

  void _delete() {
    final actions = LibraryActions.of(context);
    final copy = widget.copy!;
    actions.removeCopy(copy);
    context
      ..undoable('Copy removed', () => actions.addCopy(copy))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final series = library.seriesOf(widget.issue.seriesId)!;
    final value = guideValueCents(
      series,
      widget.issue.issue,
      _grade,
      variant: _variant,
      isSigned: _isSigned,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.copy == null ? 'Add copy' : 'Edit copy'),
        actions: [
          if (widget.copy != null)
            IconButton(
              tooltip: 'Delete copy',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            InkPanel(
              child: IssueRow(
                series: series,
                issue: widget.issue.issue,
                subtitle: 'Guide value at ${_grade.label}',
                trailing: Text(
                  Fmt.money(value / 100),
                  style: context.text.titleLarge,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Grade', style: context.text.titleSmall),
            const SizedBox(height: 8),
            ChoiceChips<Grade>(
              values: Grade.values,
              selected: _grade,
              labelOf: (g) => g.label,
              onSelected: (g) => setState(() => _grade = g),
            ),
            const SizedBox(height: 16),
            Text('Edition', style: context.text.titleSmall),
            const SizedBox(height: 8),
            ChoiceChips<String>(
              values: Copy.variants,
              selected: _variant,
              onSelected: (v) => setState(() => _variant = v),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _paid,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: Validators.number(min: 0, max: 100000),
              decoration: const InputDecoration(
                labelText: 'Price paid',
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String?>(
              initialValue: _boxId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Storage box'),
              items: [
                const DropdownMenuItem(child: Text('Unfiled')),
                for (final box in library.boxes)
                  DropdownMenuItem(
                    value: box.id,
                    enabled:
                        box.id == widget.copy?.boxId || !library.isBoxFull(box),
                    child: Text(
                      library.isBoxFull(box) ? '${box.name} (full)' : box.name,
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _boxId = id),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_rounded),
              label: Text('Acquired ${Fmt.date(_acquired)}'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Signed by a creator'),
              value: _isSigned,
              onChanged: (v) => setState(() => _isSigned = v),
            ),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Where you found it, defects, provenance',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Save copy')),
          ],
        ),
      ),
    );
  }
}
