import 'package:parcelo/core/core.dart';

import '../../data/catalog.dart';
import '../../domain/quote.dart';
import '../../domain/shipment.dart';

/// Chooses what the driver does with a parcel.
class DropOffPage extends StatefulWidget {
  const DropOffPage({super.key, required this.shipment});

  final Shipment shipment;

  @override
  State<DropOffPage> createState() => _DropOffPageState();
}

class _DropOffPageState extends State<DropOffPage> {
  final _form = GlobalKey<FormState>();
  late DropOff _choice = widget.shipment.dropOff;
  late final _note = TextEditingController(
    text: _isText(widget.shipment.dropOff) ? widget.shipment.dropOffNote : '',
  );
  late String _point = widget.shipment.dropOff == DropOff.pickupPoint
      ? widget.shipment.dropOffNote
      : pickupPoints.first.name;
  late DateTime _day = _days.first;

  static bool _isText(DropOff choice) =>
      choice == DropOff.safePlace || choice == DropOff.neighbour;

  /// Next five working days from the later of tomorrow and the due date.
  late final List<DateTime> _days = () {
    final now = DateTime.now();
    final due = widget.shipment.eta.dateOnly;
    final from = due.isAfter(now.dateOnly)
        ? due.subtract(const Duration(days: 1))
        : now;
    return [for (var i = 1; i <= 5; i++) addWorkingDays(from, i)];
  }();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final isMissed = widget.shipment.status == ShipmentStatus.attempted;
    context.read<CollectionCubit<Shipment>>().update(
      widget.shipment.redirect(
        dropOff: _choice,
        note: switch (_choice) {
          DropOff.door => '',
          DropOff.pickupPoint => _point,
          _ => _note.text.trim(),
        },
        eta: isMissed || _choice == DropOff.door
            ? _day.add(const Duration(hours: 18))
            : widget.shipment.eta,
        now: DateTime.now(),
      ),
    );
    context
      ..pop<void>()
      ..toast('The driver has your instructions');
  }

  @override
  Widget build(BuildContext context) {
    final isMissed = widget.shipment.status == ShipmentStatus.attempted;
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery options')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              'What should happen with ${widget.shipment.title}?',
              style: context.text.titleLarge,
            ),
            const SizedBox(height: 14),
            RadioGroup<DropOff>(
              groupValue: _choice,
              onChanged: (choice) => setState(() => _choice = choice!),
              child: Card(
                child: Column(
                  children: [
                    for (final (i, choice) in DropOff.values.indexed) ...[
                      if (i > 0) const Divider(indent: 56),
                      RadioListTile(value: choice, title: Text(choice.label)),
                    ],
                  ],
                ),
              ),
            ),
            if (_isText(_choice)) ...[
              const SizedBox(height: 16),
              TextFormField(
                key: ValueKey(_choice),
                controller: _note,
                maxLength: 60,
                validator: Validators.required,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: _choice == DropOff.safePlace
                      ? 'Where exactly?'
                      : 'Name and door number',
                  hintText: _choice == DropOff.safePlace
                      ? 'In the porch, behind the planter'
                      : 'Ines, number 29',
                ),
              ),
            ],
            if (_choice == DropOff.pickupPoint) ...[
              const SectionHeader('Pickup points nearby'),
              RadioGroup<String>(
                groupValue: _point,
                onChanged: (name) => setState(() => _point = name!),
                child: Card(
                  child: Column(
                    children: [
                      for (final (i, point) in pickupPoints.indexed) ...[
                        if (i > 0) const Divider(indent: 56),
                        RadioListTile(
                          value: point.name,
                          title: Text('${point.name}, ${point.metres} m'),
                          subtitle: Text('${point.street}\n${point.hours}'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            if (isMissed || _choice == DropOff.door) ...[
              const SectionHeader('Deliver on'),
              ChoiceChips<DateTime>(
                values: _days,
                selected: _day,
                labelOf: Fmt.weekday,
                onSelected: (day) => setState(() => _day = day),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 14),
        child: FilledButton(
          onPressed: _save,
          child: const Text('Send to the driver'),
        ),
      ),
    );
  }
}
