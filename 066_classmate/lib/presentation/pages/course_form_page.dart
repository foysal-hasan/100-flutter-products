import 'package:classmate/core/core.dart';

import '../../domain/course.dart';
import '../planner_context.dart';
import '../widgets/labeled_value.dart';
import '../widgets/meeting_sheet.dart';
import '../widgets/weights_editor.dart';

const _swatches = [
  0xFF2563EB,
  0xFF7C3AED,
  0xFFDB2777,
  0xFFDC2626,
  0xFFD97706,
  0xFF059669,
  0xFF0891B2,
];

class CourseFormPage extends StatefulWidget {
  const CourseFormPage({super.key, this.course});

  final Course? course;

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.course?.name);
  late final _code = TextEditingController(text: widget.course?.code);
  late final _teacher = TextEditingController(text: widget.course?.teacher);
  late final _room = TextEditingController(text: widget.course?.room);
  late List<Meeting> _meetings = [...?widget.course?.meetings];
  late List<GradeWeight> _weights =
      widget.course?.weights ??
      const [
        GradeWeight('Homework', 30),
        GradeWeight('Midterm', 30),
        GradeWeight('Final exam', 40),
      ];
  late int _credits = widget.course?.credits ?? 3;
  late int _color = widget.course?.color ?? _swatches.first;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _teacher.dispose();
    _room.dispose();
    super.dispose();
  }

  Future<void> _editMeeting([int? index]) async {
    final result = await context.sheet<Meeting>(
      (_) => MeetingSheet(meeting: index == null ? null : _meetings[index]),
    );
    if (result == null || !mounted) return;
    setState(() {
      _error = null;
      _meetings =
          [
            for (final (i, m) in _meetings.indexed)
              if (i != index) m,
            result,
          ]..sort((a, b) {
            final byDay = a.weekday.compareTo(b.weekday);
            return byDay == 0 ? a.startMinute.compareTo(b.startMinute) : byDay;
          });
    });
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final planner = context.readPlanner();
    final termId = widget.course?.termId ?? planner.term?.id;
    final item = Course(
      id: widget.course?.id ?? newId(),
      termId: termId ?? '',
      name: _name.text.trim(),
      code: _code.text.trim().toUpperCase(),
      teacher: _teacher.text.trim(),
      room: _room.text.trim(),
      color: _color,
      credits: _credits,
      meetings: _meetings,
      weights: _weights,
      target: widget.course?.target ?? 85,
    );
    final total = _weights.fold(0, (s, w) => s + w.percent);
    final clash = findClash(planner.allCourses, item);
    final error = termId == null
        ? 'Add a term first, under Timetable.'
        : _meetings.isEmpty
        ? 'Add at least one weekly lesson.'
        : hasSelfClash(_meetings)
        ? 'Two lessons of this course overlap.'
        : clash != null
        ? 'A lesson clashes with ${clash.name}.'
        : total != 100
        ? 'Grade components add up to $total%, not 100%.'
        : null;
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final cubit = context.read<CollectionCubit<Course>>();
    widget.course == null ? cubit.add(item) : cubit.update(item);
    context
      ..pop<void>()
      ..toast(widget.course == null ? 'Course added' : 'Course updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.course == null ? 'New course' : 'Edit course'),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          FilledButton(onPressed: _save, child: const Text('Save course')),
        ],
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Course name'),
            validator: Validators.required,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _code,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Code'),
                  validator: Validators.required,
                ),
              ),
              Expanded(
                child: TextFormField(
                  controller: _room,
                  decoration: const InputDecoration(labelText: 'Room'),
                  validator: Validators.required,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _teacher,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Teacher'),
            validator: Validators.required,
          ),
          const FieldLabel('Weekly lessons'),
          Card(
            child: Column(
              children: [
                for (final (i, m) in _meetings.indexed) ...[
                  ListTile(
                    title: Text(
                      '${weekdayNames[m.weekday - 1]}, ${clockLabel(m.startMinute)} to ${clockLabel(m.endMinute)}',
                    ),
                    subtitle: m.room.isEmpty ? null : Text(m.room),
                    onTap: () => _editMeeting(i),
                    trailing: IconButton(
                      tooltip: 'Remove lesson',
                      onPressed: () => setState(
                        () => _meetings = [..._meetings]..removeAt(i),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
                  const Divider(indent: 16),
                ],
                ListTile(
                  leading: Icon(
                    Icons.add_rounded,
                    color: context.colors.primary,
                  ),
                  title: const Text('Add lesson'),
                  onTap: _editMeeting,
                ),
              ],
            ),
          ),
          const FieldLabel('Grade components'),
          WeightsEditor(
            weights: _weights,
            onChanged: (w) => setState(() {
              _weights = w;
              _error = null;
            }),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text('Credits', style: context.text.titleSmall)),
              QuantityStepper(
                value: _credits,
                max: 12,
                onChanged: (v) => setState(() => _credits = v),
              ),
            ],
          ),
          const FieldLabel('Colour'),
          Wrap(
            spacing: 10,
            children: [
              for (final (i, c) in _swatches.indexed)
                IconButton(
                  tooltip: 'Colour ${i + 1}',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 38,
                    height: 38,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Color(c),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => setState(() => _color = c),
                  icon: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: c == _color ? Colors.white : Colors.transparent,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
