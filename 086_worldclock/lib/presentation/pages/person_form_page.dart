import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/city.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/city_picker.dart';
import '../widgets/common.dart';

/// Creates a person, or edits [person] when given.
class PersonFormPage extends StatefulWidget {
  const PersonFormPage({super.key, this.person, this.city});

  final Person? person;

  /// Preselected city for a new person.
  final City? city;

  @override
  State<PersonFormPage> createState() => _PersonFormPageState();
}

class _PersonFormPageState extends State<PersonFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.person?.name);
  late final _role = TextEditingController(text: widget.person?.role);
  late final _notes = TextEditingController(text: widget.person?.notes);
  late City _city =
      widget.city ??
      (widget.person == null
          ? context.read<PrefsCubit>().state.home
          : catalogCity(widget.person!.cityId));
  late int _start = widget.person?.workStart ?? 9 * 60;
  late int _end = widget.person?.workEnd ?? 17 * 60;
  late List<int> _days = widget.person?.workdays ?? const [1, 2, 3, 4, 5];

  @override
  void dispose() {
    _name.dispose();
    _role.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickCity() async {
    final city = await pickCity(context);
    if (city != null && mounted) setState(() => _city = city);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final minute = await pickMinute(context, isStart ? _start : _end);
    if (minute == null || !mounted) return;
    setState(() => isStart ? _start = minute : _end = minute);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final person = Person(
      id: widget.person?.id ?? newId(),
      name: _name.text.trim(),
      role: _role.text.trim(),
      cityId: _city.id,
      workStart: _start,
      workEnd: _end,
      workdays: _days,
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Person>>();
    widget.person == null ? cubit.add(person) : cubit.update(person);
    context
      ..pop<void>()
      ..toast('${person.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.person == null ? 'New person' : 'Edit person'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _role,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Role or relation'),
            ),
            const SizedBox(height: 14),
            PickerField(
              label: 'City',
              value: '${_city.name}, ${_city.country}',
              onTap: _pickCity,
              icon: Icons.location_on_outlined,
            ),
            const SectionHeader('Working hours, their time'),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: PickerField(
                    label: 'From',
                    value: prefs.minuteOfDay(_start),
                    onTap: () => _pickTime(isStart: true),
                    icon: Icons.schedule_rounded,
                  ),
                ),
                Expanded(
                  child: PickerField(
                    label: 'To',
                    value: prefs.minuteOfDay(_end),
                    onTap: () => _pickTime(isStart: false),
                    icon: Icons.schedule_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            WeekdayPicker(
              selected: _days,
              onChanged: (days) => setState(() => _days = days),
            ),
            const SizedBox(height: 10),
            Text(
              _days.isEmpty
                  ? 'No workdays: treated as always off.'
                  : _end <= _start
                  ? 'Night shift, ends the next morning.'
                  : '${((_end - _start) / 60).toStringAsFixed(1)} hours a day.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save person')),
      ),
    );
  }
}
