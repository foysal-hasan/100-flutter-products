import 'package:volunteerly/core/core.dart';

import '../../domain/opportunity.dart';
import '../field_scope.dart';
import '../widgets/shift_form.dart';
import 'opportunity_page.dart';

/// Creates a neighbourhood activity, or changes one the user organises.
class OrganisePage extends StatefulWidget {
  const OrganisePage({super.key, this.editing});

  final Opportunity? editing;

  @override
  State<OrganisePage> createState() => _OrganisePageState();
}

class _OrganisePageState extends State<OrganisePage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.editing?.title);
  late final _place = TextEditingController(text: widget.editing?.place);
  late final _about = TextEditingController(text: widget.editing?.about);
  late final _bring = TextEditingController(
    text: widget.editing?.bring.join(', '),
  );
  late Cause _cause = widget.editing?.cause ?? Cause.nature;
  late final Set<Skill> _skills = {...?widget.editing?.skills};
  late final List<Shift> _shifts = [...?widget.editing?.shifts];

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _about.dispose();
    _bring.dispose();
    super.dispose();
  }

  Future<void> _addShift() async {
    final shift = await context.sheet<Shift>((_) => const ShiftForm());
    if (shift == null || !mounted) return;
    setState(() {
      _shifts
        ..add(shift)
        ..sort((a, b) => a.start.compareTo(b.start));
    });
  }

  void _removeShift(Shift shift) {
    if (shift.taken > 0) {
      return context.toast(
        '${shift.taken} people signed up. Talk to them first.',
      );
    }
    setState(() => _shifts.remove(shift));
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    if (_shifts.isEmpty) return context.toast('Add at least one shift');
    final cubit = context.read<CollectionCubit<Opportunity>>();
    final bring = [
      for (final item in _bring.text.split(','))
        if (item.trim().isNotEmpty) item.trim(),
    ];
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          title: _title.text.trim(),
          place: _place.text.trim(),
          about: _about.text.trim(),
          cause: _cause,
          skills: _skills.toList(),
          bring: bring,
          shifts: _shifts,
        ),
      );
      context
        ..pop<void>()
        ..toast('Activity updated');
      return;
    }
    final activity = Opportunity(
      id: newId(),
      title: _title.text.trim(),
      hostId: context.meId,
      cause: _cause,
      place: _place.text.trim(),
      about: _about.text.trim(),
      skills: _skills.toList(),
      bring: bring,
      shifts: _shifts,
    );
    cubit.add(activity);
    context.toast('Your activity is open for sign-ups');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OpportunityPage(opportunityId: activity.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit activity' : 'Organise something'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            TextFormField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What needs doing?'),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.sm),
            ChoiceChips<Cause>(
              values: Cause.values,
              selected: _cause,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _cause = c),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _place,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Where do you meet?',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _about,
              minLines: 3,
              maxLines: 7,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What should people expect?',
                alignLabelWithHint: true,
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _bring,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Things to bring, with commas (optional)',
              ),
            ),
            SectionHeader('Shifts', actionLabel: 'Add', onAction: _addShift),
            if (_shifts.isEmpty)
              OutlinedButton.icon(
                onPressed: _addShift,
                icon: const Icon(Icons.event_rounded),
                label: const Text('Add the first shift'),
              ),
            for (final s in _shifts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${Fmt.weekday(s.start)}, ${Fmt.time(s.start)}'),
                subtitle: Text(
                  '${hoursText(s.hours)} hours, ${s.taken} of ${s.capacity} places taken',
                ),
                trailing: s.end.isBefore(DateTime.now())
                    ? const Text('Done')
                    : IconButton(
                        tooltip: 'Remove shift',
                        onPressed: () => _removeShift(s),
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            const SectionHeader('Helpful skills'),
            Wrap(
              spacing: Gap.sm,
              runSpacing: Gap.xs,
              children: [
                for (final skill in Skill.values)
                  FilterChip(
                    label: Text(
                      skill.label,
                      style: TextStyle(
                        color: _skills.contains(skill)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _skills.contains(skill),
                    onSelected: (on) => setState(
                      () => on ? _skills.add(skill) : _skills.remove(skill),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save changes' : 'Open for sign-ups'),
            ),
          ],
        ),
      ),
    );
  }
}
