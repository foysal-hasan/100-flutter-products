import 'package:clinicly/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/billing.dart';
import '../../domain/doctor.dart';
import '../../domain/patient.dart';
import '../../domain/slot_finder.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/care_context.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/portrait.dart';
import '../widgets/slot_picker.dart';
import 'booked_page.dart';

/// Books a new visit, or moves [moving] to another time.
class BookingPage extends StatefulWidget {
  const BookingPage({
    super.key,
    required this.doctorId,
    this.moving,
    this.suggested,
    this.type = VisitType.consultation,
    this.patientId,
  });

  final String doctorId;
  final Appointment? moving;

  /// Preselected time, for example an earlier one that opened up.
  final DateTime? suggested;
  final VisitType type;
  final String? patientId;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _reason = TextEditingController();
  late VisitType _type = widget.moving?.type ?? widget.type;
  late VisitMode _mode = widget.moving?.mode ?? VisitMode.clinic;
  late String _patientId =
      widget.moving?.patientId ??
      widget.patientId ??
      context.read<PrefsCubit>().state.patientId;
  late DateTime? _slot = widget.suggested;
  bool _isSaving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final slot = _slot;
    if (slot == null || _isSaving) return;
    final cubit = context.read<CollectionCubit<Appointment>>();
    final moving = widget.moving;
    final reason = _reason.text.trim();
    final visit = moving != null
        ? moving.copyWith(start: slot, mode: _mode, wantsEarlier: false)
        : Appointment(
            id: newId(),
            doctorId: widget.doctorId,
            patientId: _patientId,
            start: slot,
            type: _type,
            mode: _mode,
            reason: reason.isEmpty ? _type.label : reason,
          );
    setState(() => _isSaving = true);
    final saved = await (moving == null
        ? cubit.add(visit)
        : cubit.update(visit));
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (!saved) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => BookedPage(visitId: visit.id, isMoved: moving != null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final doctor = context.doctor(widget.doctorId);
    if (doctor == null) return const Scaffold();
    final finder = context.finder;
    final slot = _slot;
    final moving = widget.moving;
    return Scaffold(
      appBar: AppBar(
        title: Text(moving == null ? 'Book a visit' : 'Move your visit'),
      ),
      bottomNavigationBar: BottomAction(
        label: slot == null
            ? 'Choose a time'
            : '${moving == null ? 'Book' : 'Move'}  ·  ${friendlyTime(slot)}',
        onPressed: slot == null || _isSaving ? null : _confirm,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          Row(
            children: [
              Portrait(doctor: doctor, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doctor.name, style: context.text.titleLarge),
                    Text(
                      moving == null
                          ? doctor.specialty.label
                          : 'Now ${friendlyTime(moving.start)}',
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (moving == null) ...[
            const FieldLabel('Who is it for?'),
            ChoiceChips<String>(
              values: [for (final p in context.patients) p.id],
              selected: _patientId,
              labelOf: context.patientName,
              onSelected: (id) => setState(() {
                _patientId = id;
                _slot = null;
              }),
            ),
            const FieldLabel('Kind of visit'),
            _TypePicker(
              doctor: doctor,
              value: _type,
              onChanged: (type) => setState(() {
                _type = type;
                _slot = null;
              }),
            ),
          ],
          if (doctor.offersVideo) ...[
            const FieldLabel('Where'),
            WrapChoice<VisitMode>(
              values: VisitMode.values,
              selected: _mode,
              labelOf: (m) => m.label,
              iconOf: (m) => m == VisitMode.video
                  ? Icons.videocam_outlined
                  : Icons.place_outlined,
              onSelected: (m) => setState(() => _mode = m),
            ),
          ],
          const FieldLabel('When'),
          SlotPicker(
            key: ValueKey((_type, _patientId)),
            slotsOn: (day) => finder.slots(
              doctor,
              day,
              type: _type,
              patientId: _patientId,
              moving: moving,
            ),
            horizon: SlotFinder.horizon,
            selected: slot,
            onSelected: (slot) => setState(() => _slot = slot),
          ),
          if (moving == null) ...[
            const FieldLabel('Reason'),
            TextField(
              controller: _reason,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'What would you like to discuss?',
              ),
            ),
            const SizedBox(height: 8),
            CostCard(
              cost: estimateCost(
                doctor,
                _type,
                context.patient(_patientId)?.plan ?? InsurancePlan.none,
              ),
              plan: context.patient(_patientId)?.plan ?? InsurancePlan.none,
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Cancel free of charge until 24 hours before. Later cancellations cost half the price. Moving is possible until 4 hours before.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypePicker extends StatelessWidget {
  const _TypePicker({
    required this.doctor,
    required this.value,
    required this.onChanged,
  });

  final Doctor doctor;
  final VisitType value;
  final ValueChanged<VisitType> onChanged;

  @override
  Widget build(BuildContext context) => Card(
    child: RadioGroup<VisitType>(
      groupValue: value,
      onChanged: (type) => onChanged(type ?? value),
      child: Column(
        children: [
          for (final type in VisitType.values)
            RadioListTile<VisitType>(
              value: type,
              title: Text(type.label),
              subtitle: Text('${type.minutes} minutes'),
              secondary: Text(
                Fmt.money(roundCents(doctor.fee * type.feeFactor), decimals: 0),
                style: context.text.titleSmall,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Price split between insurance and patient.
class CostCard extends StatelessWidget {
  const CostCard({super.key, required this.cost, required this.plan});

  final Cost cost;
  final InsurancePlan plan;

  @override
  Widget build(BuildContext context) => AppCard(
    child: MetricGrid(
      metrics: [
        Metric(label: 'Price', value: Fmt.money(cost.total)),
        Metric(
          label: cost.covered == 0 ? 'Not covered' : plan.label,
          value: cost.covered == 0
              ? Fmt.money(0)
              : '-${Fmt.money(cost.covered)}',
        ),
        Metric(label: 'You pay', value: Fmt.money(cost.due)),
      ],
    ),
  );
}
