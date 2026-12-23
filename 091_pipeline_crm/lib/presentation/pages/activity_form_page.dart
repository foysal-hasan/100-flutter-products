import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/deal.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/form_fields.dart';
import '../widgets/lookups.dart';

class ActivityFormPage extends StatefulWidget {
  const ActivityFormPage({super.key, this.dealId, this.activity});

  /// Preselected deal; chosen in the form when null.
  final String? dealId;
  final Activity? activity;

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _form = GlobalKey<FormState>();
  late final _subject = TextEditingController(text: widget.activity?.subject);
  late var _type = widget.activity?.type ?? ActivityType.call;
  late var _dealId = widget.dealId;
  late var _due = widget.activity?.due ?? _tomorrowMorning();

  static DateTime _tomorrowMorning() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 10);
  }

  @override
  void dispose() {
    _subject.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_due),
    );
    if (time == null || !mounted) return;
    setState(
      () => _due = DateTime(
        _due.year,
        _due.month,
        _due.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    SalesDesk.of(context).saveActivity(
      Activity(
        id: widget.activity?.id ?? newId(),
        dealId: _dealId!,
        ownerId: widget.activity?.ownerId ?? currentMemberId,
        type: _type,
        subject: _subject.text.trim(),
        due: _due,
      ),
    );
    context
      ..pop<void>()
      ..toast('Saved for ${Fmt.weekday(_due)}, ${Fmt.time(_due)}');
  }

  @override
  Widget build(BuildContext context) {
    final access = context.access;
    final deals = context
        .watch<CollectionCubit<Deal>>()
        .items
        .where((d) => d.id == _dealId || d.stage.isOpen && access.canEdit(d))
        .toList();
    return FormScaffold(
      title: widget.activity == null ? 'Plan activity' : 'Edit activity',
      formKey: _form,
      submitLabel: 'Save activity',
      onSubmit: _save,
      children: [
        ChoiceChips<ActivityType>(
          values: ActivityType.values,
          selected: _type,
          labelOf: (t) => t.label,
          onSelected: (t) => setState(() => _type = t),
        ),
        TextFormField(
          controller: _subject,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Subject'),
          validator: Validators.required,
        ),
        PickerField<String>(
          label: 'Deal',
          value: _dealId,
          options: {
            for (final d in deals)
              d.id: '${d.title} · ${context.company(d.companyId)?.name ?? ''}',
          },
          onChanged: (id) => setState(() => _dealId = id),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              flex: 3,
              child: DateField(
                label: 'Date',
                value: _due,
                onChanged: (d) => setState(
                  () => _due = DateTime(
                    d.year,
                    d.month,
                    d.day,
                    _due.hour,
                    _due.minute,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: TapField(
                label: 'Time',
                value: Fmt.time(_due),
                icon: Icons.schedule_rounded,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
