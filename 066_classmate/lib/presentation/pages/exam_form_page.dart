import 'package:classmate/core/core.dart';

import '../../domain/exam.dart';
import '../planner_context.dart';
import '../widgets/labeled_value.dart';

class ExamFormPage extends StatefulWidget {
  const ExamFormPage({super.key, this.exam, this.courseId});

  final Exam? exam;
  final String? courseId;

  @override
  State<ExamFormPage> createState() => _ExamFormPageState();
}

class _ExamFormPageState extends State<ExamFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.exam?.title);
  late final _room = TextEditingController(text: widget.exam?.room);
  late final _seat = TextEditingController(text: widget.exam?.seat);
  late String? _courseId = widget.exam?.courseId ?? widget.courseId;
  late DateTime _start = widget.exam?.start ?? _nextWeek();
  late int _duration = widget.exam?.duration ?? 90;

  static DateTime _nextWeek() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7, 9);
  }

  @override
  void dispose() {
    _title.dispose();
    _room.dispose();
    _seat.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _start.hour,
        _start.minute,
      ),
    );
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        picked.hour,
        picked.minute,
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final exam = Exam(
      id: widget.exam?.id ?? newId(),
      courseId: _courseId!,
      title: _title.text.trim(),
      start: _start,
      duration: _duration,
      room: _room.text.trim(),
      seat: _seat.text.trim(),
      topics: widget.exam?.topics ?? const [],
    );
    final cubit = context.read<CollectionCubit<Exam>>();
    widget.exam == null ? cubit.add(exam) : cubit.update(exam);
    context
      ..pop<void>()
      ..toast(widget.exam == null ? 'Exam added' : 'Exam updated');
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watchPlanner().courses;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exam == null ? 'New exam' : 'Edit exam'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: courses.any((c) => c.id == _courseId)
                  ? _courseId
                  : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Course'),
              items: [
                for (final c in courses)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => _courseId = v,
              validator: (v) => v == null ? 'Choose a course' : null,
            ),
            const SizedBox(height: 14),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: PickerField(
                    label: 'Date',
                    value: Fmt.weekday(_start),
                    icon: Icons.event_rounded,
                    onTap: _pickDate,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: PickerField(
                    label: 'Time',
                    value: Fmt.time(_start),
                    icon: Icons.schedule_rounded,
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const FieldLabel('Length'),
            ChoiceChips<int>(
              values: {20, 45, 60, 90, 120, 180, _duration}.toList()..sort(),
              selected: _duration,
              labelOf: (m) => '$m min',
              onSelected: (m) => setState(() => _duration = m),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _room,
                    validator: Validators.required,
                    decoration: const InputDecoration(labelText: 'Room'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _seat,
                    decoration: const InputDecoration(labelText: 'Seat'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Save exam')),
          ],
        ),
      ),
    );
  }
}
