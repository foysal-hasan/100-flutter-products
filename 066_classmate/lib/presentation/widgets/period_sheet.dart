import 'package:classmate/core/core.dart';

import '../../domain/term.dart';
import '../planner_context.dart';
import 'labeled_value.dart';

class _RangeField extends StatelessWidget {
  const _RangeField({required this.range, required this.onChanged});

  final DateTimeRange range;
  final ValueChanged<DateTimeRange> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: range,
      firstDate: DateTime(now.year - 6),
      lastDate: DateTime(now.year + 6),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => PickerField(
    label: 'Dates',
    value: '${Fmt.date(range.start)} to ${Fmt.date(range.end)}',
    icon: Icons.date_range_outlined,
    onTap: () => _pick(context),
  );
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle(this.title, {this.onDelete});

  final String title;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Expanded(child: Text(title, style: context.text.titleLarge)),
        if (onDelete != null)
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
  );
}

/// Adds or edits a term. Finished terms may store a GPA without courses.
class TermSheet extends StatefulWidget {
  const TermSheet({super.key, this.term});

  final Term? term;

  @override
  State<TermSheet> createState() => _TermSheetState();
}

class _TermSheetState extends State<TermSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.term?.name);
  late final _gpa = TextEditingController(
    text: widget.term?.recordedGpa?.toStringAsFixed(2),
  );
  late final _credits = TextEditingController(
    text: widget.term?.recordedGpa == null
        ? ''
        : '${widget.term!.recordedCredits}',
  );
  late DateTimeRange _range = widget.term == null
      ? DateTimeRange(
          start: DateTime.now().dateOnly,
          end: DateTime.now().dateOnly.add(const Duration(days: 110)),
        )
      : DateTimeRange(start: widget.term!.start, end: widget.term!.end);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _gpa.dispose();
    _credits.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final gpa = double.tryParse(_gpa.text.trim());
    final term = Term(
      id: widget.term?.id ?? newId(),
      name: _name.text.trim(),
      start: _range.start,
      end: _range.end,
      recordedGpa: gpa,
      recordedCredits: gpa == null ? 0 : int.parse(_credits.text.trim()),
    );
    final cubit = context.read<CollectionCubit<Term>>();
    final overlap = overlappingTerm(cubit.items, term);
    if (overlap != null) {
      setState(() => _error = 'These dates overlap ${overlap.name}.');
      return;
    }
    widget.term == null ? cubit.add(term) : cubit.update(term);
    context.pop();
  }

  void _delete() {
    final planner = context.readPlanner();
    final count = planner.coursesIn(widget.term!.id).length;
    if (count > 0) {
      setState(() => _error = 'Delete its $count courses first.');
      return;
    }
    context
      ..removeWithUndo(widget.term!, 'Term deleted')
      ..pop<void>();
  }

  String? _optional(String? v, String? Function(String?) rule) =>
      _gpa.text.trim().isEmpty && _credits.text.trim().isEmpty ? null : rule(v);

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(
          widget.term == null ? 'New term' : 'Edit term',
          onDelete: widget.term == null ? null : _delete,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 14),
        _RangeField(
          range: _range,
          onChanged: (r) => setState(() {
            _range = r;
            _error = null;
          }),
        ),
        const FieldLabel('Finished term without courses here (optional)'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: TextFormField(
                controller: _gpa,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) =>
                    _optional(v, Validators.number(min: 0, max: 4)),
                decoration: const InputDecoration(labelText: 'GPA'),
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: _credits,
                keyboardType: TextInputType.number,
                validator: (v) => _optional(
                  v,
                  (v) => int.tryParse(v?.trim() ?? '') == null
                      ? 'Enter a whole number'
                      : Validators.number(min: 1, max: 60)(v),
                ),
                decoration: const InputDecoration(labelText: 'Credits'),
              ),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: TextStyle(color: context.colors.error)),
          ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _save, child: const Text('Save term')),
      ],
    ),
  );
}

class BreakSheet extends StatefulWidget {
  const BreakSheet({super.key, this.schoolBreak});

  final SchoolBreak? schoolBreak;

  @override
  State<BreakSheet> createState() => _BreakSheetState();
}

class _BreakSheetState extends State<BreakSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.schoolBreak?.name);
  late DateTimeRange _range = widget.schoolBreak == null
      ? DateTimeRange(
          start: DateTime.now().dateOnly,
          end: DateTime.now().dateOnly,
        )
      : DateTimeRange(
          start: widget.schoolBreak!.start,
          end: widget.schoolBreak!.end,
        );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final item = SchoolBreak(
      id: widget.schoolBreak?.id ?? newId(),
      name: _name.text.trim(),
      start: _range.start,
      end: _range.end,
    );
    final cubit = context.read<CollectionCubit<SchoolBreak>>();
    widget.schoolBreak == null ? cubit.add(item) : cubit.update(item);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetTitle(
          widget.schoolBreak == null ? 'New break' : 'Edit break',
          onDelete: widget.schoolBreak == null
              ? null
              : () {
                  context
                    ..removeWithUndo(widget.schoolBreak!, 'Break deleted')
                    ..pop<void>();
                },
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: 14),
        _RangeField(
          range: _range,
          onChanged: (r) => setState(() => _range = r),
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _save, child: const Text('Save break')),
      ],
    ),
  );
}
