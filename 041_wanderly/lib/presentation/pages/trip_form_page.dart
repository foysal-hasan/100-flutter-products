import 'package:wanderly/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/destination.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../travel_context.dart';
import '../widgets/form_fields.dart';
import '../widgets/scene.dart';

/// Plans a new trip, optionally to [destination], or edits [trip].
class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, this.destination, this.trip});

  final Destination? destination;
  final Trip? trip;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  final _form = GlobalKey<FormState>();
  late String _currency =
      widget.trip?.currency ?? context.read<PreferencesCubit>().state.currency;
  late final _title = TextEditingController(
    text:
        widget.trip?.title ??
        (widget.destination == null
            ? ''
            : '${widget.destination!.name} escape'),
  );
  late final _place = TextEditingController(
    text: widget.trip?.place ?? widget.destination?.fullName,
  );
  late final _budget = TextEditingController(
    text: (widget.trip?.budget ?? _suggestedBudget).toStringAsFixed(0),
  );
  late DateTime _start =
      widget.trip?.start ??
      DateTime.now().add(const Duration(days: 14)).dateOnly;
  late int _days = widget.trip?.days ?? 4;
  late String _style =
      widget.trip?.style ?? widget.destination?.style ?? 'City';
  late bool _budgetEdited = widget.trip != null;

  double get _suggestedBudget =>
      (widget.destination?.dailyCost ?? 150) *
      _days *
      Currencies.rate('USD', _currency);

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _budget.dispose();
    super.dispose();
  }

  void _refreshBudget() {
    if (!_budgetEdited) _budget.text = _suggestedBudget.toStringAsFixed(0);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: _start.isBefore(today) ? _start : today,
      lastDate: today.add(const Duration(days: 730)),
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<TripCubit>();
    final current = widget.trip == null ? null : cubit.byId(widget.trip!.id);
    final beyond = current?.activitiesBeyond(_days) ?? 0;
    if (beyond > 0) {
      final confirmed = await context.confirm(
        title: 'Shorten the trip?',
        message:
            '$beyond planned ${beyond == 1 ? 'activity moves' : 'activities move'} '
            'to the new last day.',
        action: 'Shorten',
      );
      if (!confirmed || !mounted) return;
    }
    final budget = double.parse(_budget.text.replaceAll(',', ''));
    final saved = current != null
        ? await cubit.update(
            current
                .resized(_days)
                .copyWith(
                  title: _title.text.trim(),
                  place: _place.text.trim(),
                  start: _start,
                  budget: budget,
                  style: _style,
                ),
          )
        : await cubit.add(_newTrip(budget));
    if (!mounted || !saved) return;
    context
      ..toast(current == null ? 'Trip created' : 'Trip updated')
      ..pop<void>();
  }

  Trip _newTrip(double budget) => Trip(
    id: newId(),
    title: _title.text.trim(),
    place: _place.text.trim(),
    start: _start,
    days: _days,
    budget: budget,
    currency: _currency,
    style: _style,
    destinationId: widget.destination?.id,
    color: widget.destination?.color ?? 0xFF0D9488,
    packing: [
      for (final name in const ['Passport', 'Phone charger', 'Toiletries'])
        PackingItem(id: newId(), name: name),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;
    final isOffSeason = destination != null && !destination.isGoodIn(_start);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.trip == null ? 'New trip' : 'Edit trip'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            SizedBox(
              height: 130,
              child: Scene(
                color: Color(
                  widget.trip?.color ?? destination?.color ?? 0xFF0D9488,
                ),
                style: _style,
                seed: _title.text.length,
                radius: 22,
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('tripTitle'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Trip name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const ValueKey('tripPlace'),
              controller: _place,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(
                labelText: 'Destination',
                hintText: 'City, Country',
              ),
            ),
            const SizedBox(height: 14),
            ChoiceChips<String>(
              values: const ['City', 'Beach', 'Mountain', 'Nature'],
              selected: _style,
              onSelected: (v) => setState(() => _style = v),
            ),
            const SizedBox(height: 14),
            PickerField(
              icon: Icons.event_outlined,
              label: 'First day',
              value: Fmt.pattern('EEE, d MMM y', _start),
              onTap: _pickDate,
            ),
            if (isOffSeason)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${Fmt.pattern('MMMM', _start)} is outside the best months '
                  'for ${destination.name}.',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Number of days',
                    style: context.text.titleMedium,
                  ),
                ),
                QuantityStepper(
                  value: _days,
                  max: Trip.maxDays,
                  onChanged: (v) => setState(() {
                    _days = v;
                    _refreshBudget();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _budget,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _budgetEdited = true,
                    validator: Validators.number(min: 1, max: 1000000000),
                    decoration: const InputDecoration(labelText: 'Budget'),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: CurrencyField(
                    value: _currency,
                    // Existing amounts are not converted.
                    onChanged: widget.trip != null
                        ? null
                        : (code) => setState(() {
                            _currency = code;
                            _refreshBudget();
                          }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _save,
              child: Text(widget.trip == null ? 'Create trip' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
