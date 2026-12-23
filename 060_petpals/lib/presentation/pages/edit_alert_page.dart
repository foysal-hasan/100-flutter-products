import 'package:petpals/core/core.dart';

import '../../domain/people.dart';
import '../../domain/pet.dart';
import '../pet_scope.dart';
import 'alert_page.dart';

/// Reports a missing or found pet, or changes an own alert.
class EditAlertPage extends StatefulWidget {
  const EditAlertPage({super.key, this.pet, this.editing});

  /// Preselects a family pet as missing.
  final Pet? pet;
  final PetAlert? editing;

  @override
  State<EditAlertPage> createState() => _EditAlertPageState();
}

class _EditAlertPageState extends State<EditAlertPage> {
  final _form = GlobalKey<FormState>();
  late Pet? _pet = widget.pet;
  late bool _isLost = widget.editing?.isLost ?? true;
  late Species _species = widget.editing?.species ?? Species.dog;
  late DateTime _at = widget.editing?.at ?? DateTime.now();
  late final _title = TextEditingController(
    text: widget.editing?.title ?? _titleFor(widget.pet),
  );
  late final _place = TextEditingController(text: widget.editing?.place);
  late final _details = TextEditingController(text: widget.editing?.details);

  static String? _titleFor(Pet? pet) =>
      pet == null ? null : '${pet.name}, ${pet.breed}';

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _details.dispose();
    super.dispose();
  }

  void _choosePet(Pet? pet) => setState(() {
    _pet = pet;
    _title.text = _titleFor(pet) ?? '';
  });

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _at,
      firstDate: DateTime(now.year, now.month - 3),
      lastDate: now,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (time == null || !mounted) return;
    final picked = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    setState(() => _at = picked.isAfter(now) ? now : picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<PetAlert>>();
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          title: _title.text.trim(),
          place: _place.text.trim(),
          details: _details.text.trim(),
          at: _at,
        ),
      );
      context
        ..pop<void>()
        ..toast('Alert updated');
      return;
    }
    final alert = PetAlert(
      id: newId(),
      authorId: context.meId,
      isLost: _isLost,
      petId: _isLost ? _pet?.id : null,
      species: _isLost ? _pet?.species ?? _species : _species,
      color: _isLost ? _pet?.color ?? _neutral : _neutral,
      title: _title.text.trim(),
      details: _details.text.trim(),
      place: _place.text.trim(),
      distanceKm: 0,
      at: _at,
    );
    cubit.add(alert);
    context.toast('Your neighbours can see it now');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => AlertPage(alertId: alert.id)),
    );
  }

  static const _neutral = Color(0xFFA8A29E);

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editing != null;
    final view = context.watchPets();
    final candidates = view.family
        .where((p) => view.activeAlertFor(p.id) == null)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit alert' : 'New alert')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (!isEditing) ...[
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: true, label: Text('My pet is missing')),
                  ButtonSegment(value: false, label: Text('I found a pet')),
                ],
                selected: {_isLost},
                onSelectionChanged: (s) => setState(() {
                  _isLost = s.first;
                  if (!_isLost && _pet != null) _choosePet(null);
                }),
              ),
              const SizedBox(height: Gap.lg),
              if (_isLost && candidates.isNotEmpty) ...[
                ChoiceChips<Pet?>(
                  values: [...candidates, null],
                  selected: _pet,
                  labelOf: (p) => p?.name ?? 'Another pet',
                  onSelected: _choosePet,
                ),
                const SizedBox(height: Gap.lg),
              ],
              if (!_isLost || _pet == null) ...[
                ChoiceChips<Species>(
                  values: Species.values,
                  selected: _species,
                  labelOf: (s) => s.label,
                  onSelected: (s) => setState(() => _species = s),
                ),
                const SizedBox(height: Gap.lg),
              ],
            ],
            TextFormField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _isLost
                    ? 'Name and looks'
                    : 'What does it look like?',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _place,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _isLost ? 'Last seen at' : 'Found at',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            OutlinedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule_rounded),
              label: Text('${Fmt.weekday(_at)}, ${Fmt.time(_at)}'),
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _details,
              minLines: 4,
              maxLines: 8,
              maxLength: 400,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: _isLost
                    ? 'Collar, character, what to do and what not to do'
                    : 'Collar, condition, where it is now',
              ),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.md),
            FilledButton(
              onPressed: _save,
              child: Text(isEditing ? 'Save changes' : 'Alert the neighbours'),
            ),
          ],
        ),
      ),
    );
  }
}
