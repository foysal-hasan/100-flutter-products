import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../../domain/gradebook.dart';
import '../planner_context.dart';
import 'labeled_value.dart';

/// Adds or edits a mark of [course].
class GradeSheet extends StatefulWidget {
  const GradeSheet({super.key, required this.course, this.item});

  final Course course;
  final GradeItem? item;

  @override
  State<GradeSheet> createState() => _GradeSheetState();
}

class _GradeSheetState extends State<GradeSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.item?.title);
  late final _score = TextEditingController(text: _text(widget.item?.score));
  late final _outOf = TextEditingController(
    text: _text(widget.item?.outOf ?? 100),
  );
  late String _category =
      widget.item?.category ?? widget.course.weights.first.name;
  late DateTime _date = widget.item?.date ?? DateTime.now();

  static String _text(double? v) => v == null
      ? ''
      : v == v.roundToDouble()
      ? '${v.round()}'
      : '$v';

  @override
  void dispose() {
    _title.dispose();
    _score.dispose();
    _outOf.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final item = GradeItem(
      id: widget.item?.id ?? newId(),
      courseId: widget.course.id,
      category: _category,
      title: _title.text.trim(),
      score: double.parse(_score.text.trim()),
      outOf: double.parse(_outOf.text.trim()),
      date: _date,
    );
    final cubit = context.read<CollectionCubit<GradeItem>>();
    widget.item == null ? cubit.add(item) : cubit.update(item);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.item == null ? 'New mark' : 'Edit mark',
                style: context.text.titleLarge,
              ),
            ),
            if (widget.item case final item?)
              IconButton(
                tooltip: 'Delete mark',
                onPressed: () {
                  context
                    ..removeWithUndo(item, 'Mark deleted')
                    ..pop<void>();
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'What was graded'),
        ),
        const SizedBox(height: 14),
        ChoiceChips<String>(
          values: [for (final w in widget.course.weights) w.name],
          selected: _category,
          onSelected: (c) => setState(() => _category = c),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: TextFormField(
                controller: _score,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 0, max: 10000),
                decoration: const InputDecoration(labelText: 'Points'),
              ),
            ),
            Expanded(
              child: TextFormField(
                controller: _outOf,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: Validators.number(min: 1, max: 10000),
                decoration: const InputDecoration(labelText: 'Out of'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        PickerField(
          label: 'Date',
          value: Fmt.date(_date),
          icon: Icons.event_rounded,
          onTap: _pickDate,
        ),
        const SizedBox(height: 20),
        FilledButton(onPressed: _save, child: const Text('Save mark')),
      ],
    ),
  );
}
