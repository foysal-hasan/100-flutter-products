import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../../domain/medication.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/person_switcher.dart';

class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  void _delete(BuildContext context, Person person, List<Medication> meds) {
    if (meds.isNotEmpty) {
      return context.toast("Delete ${person.name}'s medications first");
    }
    final prefs = context.read<PrefsCubit>();
    if (prefs.state.personId == person.id) prefs.selectPerson(Person.selfId);
    context.removeWithUndo<Person>(person, '${person.name} removed');
  }

  @override
  Widget build(BuildContext context) {
    final medications = context.medications;
    return Scaffold(
      appBar: AppBar(title: const Text('People')),
      bottomNavigationBar: BottomAction(
        label: 'Add a person',
        icon: Icons.person_add_alt_rounded,
        onPressed: () => context.sheet<void>((_) => const _PersonForm()),
      ),
      body: CollectionView<Person>(
        builder: (context, people) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            Text(
              'Keep track of medication for the people you look after.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final person in people)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoRow(
                  leading: PersonAvatar(personId: person.id, size: 52),
                  title: context.personName(person.id),
                  subtitle:
                      '${person.relation}, ${medications.where((m) => m.personId == person.id).length} medications',
                  trailing: person.isSelf
                      ? null
                      : IconButton(
                          tooltip: 'Remove ${person.name}',
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () => _delete(
                            context,
                            person,
                            medications
                                .where((m) => m.personId == person.id)
                                .toList(),
                          ),
                        ),
                  onTap: person.isSelf
                      ? null
                      : () => context.sheet<void>(
                          (_) => _PersonForm(person: person),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonForm extends StatefulWidget {
  const _PersonForm({this.person});

  final Person? person;

  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  static const _relations = [
    'Partner',
    'Mother',
    'Father',
    'Daughter',
    'Son',
    'Other',
  ];
  static const _colors = [0xFF7C5CD6, 0xFFDB5A8B, 0xFF12947F, 0xFFC77A12];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.person?.name);
  late String _relation = widget.person?.relation ?? _relations.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Person>>();
    final person = Person(
      id: widget.person?.id ?? newId(),
      name: _name.text.trim(),
      relation: _relation,
      color:
          widget.person?.color ?? _colors[cubit.items.length % _colors.length],
    );
    context.pop<void>();
    await (widget.person == null ? cubit.add(person) : cubit.update(person));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.person == null ? 'Add a person' : 'Edit person',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const FieldLabel('Relation'),
        WrapChoice<String>(
          values: _relations,
          selected: _relation,
          labelOf: (r) => r,
          onSelected: (r) => setState(() => _relation = r),
        ),
        const SizedBox(height: 22),
        FilledButton(onPressed: _save, child: const Text('Save person')),
      ],
    ),
  );
}
