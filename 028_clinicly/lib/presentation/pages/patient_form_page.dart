import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/patient.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';

class PatientFormPage extends StatefulWidget {
  const PatientFormPage({super.key, this.patient});

  final Patient? patient;

  @override
  State<PatientFormPage> createState() => _PatientFormPageState();
}

class _PatientFormPageState extends State<PatientFormPage> {
  static const _relations = [
    'Partner',
    'Daughter',
    'Son',
    'Mother',
    'Father',
    'Other',
  ];

  final _form = GlobalKey<FormState>();
  late final Patient? _old = widget.patient;
  late final _name = TextEditingController(text: _old?.name);
  late final _memberId = TextEditingController(text: _old?.memberId);
  late final _allergies = TextEditingController(text: _old?.allergies);
  late final _conditions = TextEditingController(text: _old?.conditions);
  late String _relation = _old?.relation ?? _relations.first;
  late DateTime? _birthDate = _old?.birthDate;
  late InsurancePlan _plan = _old?.plan ?? InsurancePlan.none;

  bool get _isSelf => _old?.isSelf ?? false;

  @override
  void dispose() {
    for (final c in [_name, _memberId, _allergies, _conditions]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final birthDate = _birthDate;
    if (birthDate == null) return context.toast('Add the date of birth');
    final patient = Patient(
      id: _old?.id ?? newId(),
      name: _name.text.trim(),
      relation: _relation,
      birthDate: birthDate,
      plan: _plan,
      memberId: _plan == InsurancePlan.none ? '' : _memberId.text.trim(),
      allergies: _allergies.text.trim(),
      conditions: _conditions.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Patient>>();
    context.pop<void>();
    await (_old == null ? cubit.add(patient) : cubit.update(patient));
  }

  void _delete() {
    final patient = _old!;
    final hasVisits = context.read<CollectionCubit<Appointment>>().items.any(
      (a) => a.patientId == patient.id && a.isUpcoming(DateTime.now()),
    );
    if (hasVisits) {
      return context.toast("Cancel ${patient.name}'s upcoming visits first");
    }
    final prefs = context.read<PrefsCubit>();
    if (prefs.state.patientId == patient.id) prefs.setPatient(Patient.selfId);
    context
      ..removeWithUndo<Patient>(patient, '${patient.name} removed')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_old == null ? 'Add a person' : 'Patient details'),
      actions: [
        if (_old != null && !_isSelf)
          IconButton(
            tooltip: 'Remove person',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    bottomNavigationBar: BottomAction(label: 'Save', onPressed: _save),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          if (!_isSelf) ...[
            TextFormField(
              controller: _name,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'First name'),
            ),
            const SizedBox(height: 14),
            WrapChoice<String>(
              values: _relations,
              selected: _relation,
              labelOf: (r) => r,
              onSelected: (r) => setState(() => _relation = r),
            ),
            const SizedBox(height: 18),
          ],
          DateTimeField(
            label: 'Date of birth',
            withTime: false,
            value: _birthDate,
            firstDate: DateTime(1905),
            lastDate: DateTime.now(),
            onChanged: (d) => setState(() => _birthDate = d),
          ),
          const FieldLabel('Insurance'),
          DropdownButtonFormField<InsurancePlan>(
            initialValue: _plan,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Plan'),
            items: [
              for (final plan in InsurancePlan.values)
                DropdownMenuItem(value: plan, child: Text(plan.label)),
            ],
            onChanged: (plan) => setState(() => _plan = plan ?? _plan),
          ),
          if (_plan != InsurancePlan.none) ...[
            const SizedBox(height: 14),
            TextFormField(
              controller: _memberId,
              validator: Validators.required,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Member number'),
            ),
          ],
          const FieldLabel('Medical background'),
          TextFormField(
            controller: _allergies,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Allergies'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _conditions,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Conditions and operations',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
    ),
  );
}
