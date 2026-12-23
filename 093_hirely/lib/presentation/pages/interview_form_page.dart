import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../../domain/interview.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class InterviewFormPage extends StatefulWidget {
  const InterviewFormPage({
    super.key,
    required this.applicationId,
    this.interview,
  });

  final String applicationId;
  final Interview? interview;

  @override
  State<InterviewFormPage> createState() => _InterviewFormPageState();
}

class _InterviewFormPageState extends State<InterviewFormPage> {
  final _form = GlobalKey<FormState>();
  late final _place = TextEditingController(text: widget.interview?.place);
  late var _kind = widget.interview?.kind ?? InterviewKind.video;
  late var _start = widget.interview?.start ?? _default();
  late var _minutes = widget.interview?.minutes ?? 45;

  static DateTime _default() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 3, 10);
  }

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        _start.year,
        _start.month,
        _start.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Interview get _interview => Interview(
    id: widget.interview?.id ?? newId(),
    applicationId: widget.applicationId,
    kind: _kind,
    start: _start,
    minutes: _minutes,
    place: _place.text.trim(),
    done: widget.interview?.done ?? const {},
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    CareerDesk.of(context).saveInterview(_interview);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final candidate = _interview;
    final clash = context
        .watch<CollectionCubit<Interview>>()
        .items
        .where(candidate.overlaps)
        .firstOrNull;
    final other = clash == null
        ? null
        : context.watch<CollectionCubit<Application>>().byId(
            clash.applicationId,
          );
    return FormScaffold(
      title: widget.interview == null ? 'Add interview' : 'Edit interview',
      formKey: _form,
      submitLabel: 'Save interview',
      onSubmit: clash == null ? _save : null,
      children: [
        WrapChips<InterviewKind>(
          values: InterviewKind.values,
          selected: _kind,
          labelOf: (k) => k.label,
          onSelected: (k) => setState(() => _kind = k),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              flex: 3,
              child: DateField(
                label: 'Date',
                value: _start,
                onChanged: (d) => setState(
                  () => _start = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    _start.hour,
                    _start.minute,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: TapField(
                label: 'Time',
                value: Fmt.time(_start),
                icon: Icons.schedule_rounded,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
        WrapChips<int>(
          values: const [30, 45, 60, 90, 120],
          selected: _minutes,
          labelOf: (m) => '$m min',
          onSelected: (m) => setState(() => _minutes = m),
        ),
        TextFormField(
          controller: _place,
          decoration: InputDecoration(
            labelText: switch (_kind) {
              InterviewKind.phone => 'Phone number',
              InterviewKind.video => 'Call link',
              InterviewKind.onsite => 'Address',
            },
          ),
          validator: Validators.required,
        ),
        if (clash != null)
          Callout(
            'This overlaps with your ${Fmt.time(clash.start)} interview at ${other == null ? 'another company' : context.job(other.jobId)?.company ?? 'another company'}.',
            icon: Icons.event_busy_rounded,
            color: context.colors.error,
          ),
      ],
    );
  }
}
