import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/patient.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import 'patient_form_page.dart';

/// Confirms details and prepares the doctor before a visit.
class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key, required this.visit});

  final Appointment visit;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  static const _since = [
    'Today',
    'A few days',
    'A few weeks',
    'Longer',
    'No complaint',
  ];

  final _symptoms = TextEditingController();
  final _medicines = TextEditingController();
  String _duration = _since.last;
  bool _isConfirmed = false;

  @override
  void dispose() {
    _symptoms.dispose();
    _medicines.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final symptoms = _symptoms.text.trim();
    final medicines = _medicines.text.trim();
    final intake = [
      if (symptoms.isNotEmpty) symptoms,
      'Since: ${_duration.toLowerCase()}',
      if (medicines.isNotEmpty) 'Takes: $medicines',
    ].join('\n');
    final cubit = context.read<CollectionCubit<Appointment>>();
    final saved = await cubit.update(widget.visit.copyWith(intake: intake));
    if (!saved || !mounted) return;
    context
      ..toast('You are checked in')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final patient = context.patient(widget.visit.patientId);
    return Scaffold(
      appBar: AppBar(title: const Text('Online check-in')),
      bottomNavigationBar: BottomAction(
        label: _isConfirmed ? 'Check in' : 'Confirm your details first',
        onPressed: _isConfirmed ? _submit : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          if (patient != null) _PatientCard(patient: patient),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('These details are correct'),
            value: _isConfirmed,
            onChanged: (on) => setState(() => _isConfirmed = on ?? false),
          ),
          const FieldLabel('What brings you in?', top: 10),
          TextField(
            controller: _symptoms,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: widget.visit.reason),
          ),
          const FieldLabel('Since when?'),
          WrapChoice<String>(
            values: _since,
            selected: _duration,
            labelOf: (s) => s,
            onSelected: (s) => setState(() => _duration = s),
          ),
          const FieldLabel('Medicines you take now'),
          TextField(
            controller: _medicines,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Name and strength'),
          ),
          const SizedBox(height: 14),
          Text(
            'For anything urgent call your local emergency number. Check-in answers are read shortly before the visit.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) => InfoRow(
    leading: Avatar(context.patientName(patient.id), size: 48),
    title:
        '${context.patientName(patient.id)}, ${patient.ageOn(DateTime.now())}',
    subtitle: [
      patient.plan.label,
      patient.allergies.isEmpty
          ? 'No allergies on file'
          : 'Allergies: ${patient.allergies}',
    ].join('\n'),
    trailing: const Icon(Icons.edit_outlined, size: 20),
    onTap: () => context.push<void>(PatientFormPage(patient: patient)),
  );
}
