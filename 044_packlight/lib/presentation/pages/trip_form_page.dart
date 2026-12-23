import 'package:packlight/core/core.dart';

import '../../domain/gear.dart';
import '../../domain/generator.dart';
import '../../domain/trip.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';
import 'trip_page.dart';
import '../widgets/trip_form_parts.dart';

/// Plans a trip and writes its list, starting from [template] when given, or
/// edits the dates and climate of [trip].
class TripFormPage extends StatefulWidget {
  const TripFormPage({super.key, this.trip, this.template});

  final Trip? trip;
  final PackTemplate? template;

  @override
  State<TripFormPage> createState() => _TripFormPageState();
}

class _TripFormPageState extends State<TripFormPage> {
  static const _tasks = [
    ('Hold the mail', 3),
    ('Empty the fridge', 2),
    ('Water the plants', 1),
    ('Check in online', 1),
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.trip?.name ?? widget.template?.name,
  );
  late String _type =
      widget.trip?.type ?? widget.template?.type ?? tripTypes.first;
  late DateTimeRange _dates = widget.trip == null
      ? DateTimeRange(start: _day(14), end: _day(19))
      : DateTimeRange(start: widget.trip!.departs, end: widget.trip!.returns);
  late RangeValues _climate = widget.trip == null
      ? _usualClimate(_type)
      : RangeValues(widget.trip!.low.toDouble(), widget.trip!.high.toDouble());
  final Set<String> _activities = {};
  final Set<LuggageKind> _bags = {LuggageKind.carryOn, LuggageKind.personal};
  bool _expectsRain = false;

  static DateTime _day(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  static RangeValues _usualClimate(String type) => switch (type) {
    'Beach' => const RangeValues(22, 30),
    'Winter' => const RangeValues(-8, 2),
    'Hiking' => const RangeValues(5, 17),
    _ => const RangeValues(11, 20),
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  int get _nights => _dates.duration.inHours < 1
      ? 0
      : DateTime.utc(_dates.end.year, _dates.end.month, _dates.end.day)
            .difference(
              DateTime.utc(
                _dates.start.year,
                _dates.start.month,
                _dates.start.day,
              ),
            )
            .inDays;

  TripPlan get _plan => TripPlan(
    type: _type,
    nights: _nights,
    low: _climate.start.round(),
    high: _climate.end.round(),
    laundryEvery: context.read<PreferencesCubit>().state.laundryEvery,
    expectsRain: _expectsRain,
    activities: _activities,
  );

  List<Luggage> get _luggage => [
    for (final kind in LuggageKind.values)
      if (_bags.contains(kind))
        Luggage(
          id: kind.name,
          name: kind.label,
          kind: kind,
          limitGrams: kind.usualLimit,
          tareGrams: kind.usualTare,
        ),
  ];

  List<PackItem> _items() {
    final template = widget.template;
    if (template != null) {
      return [
        for (final i in template.items)
          i.fresh(id: newId(), luggageId: bestBag(i, _luggage)?.id),
      ];
    }
    return [
      for (final i in generateItems(
        _plan,
        luggage: _luggage,
        closet: context.read<GearCubit>().items,
        trips: context.read<TripCubit>().items,
      ))
        i.copyWith(id: newId()),
    ];
  }

  Future<void> _pickDates() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: _dates.start.isBefore(_day(0)) ? _dates.start : _day(0),
      lastDate: _day(730),
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<TripCubit>();
    final plan = _plan;
    if (widget.trip != null) {
      final latest = cubit.byId(widget.trip!.id) ?? widget.trip!;
      final saved = await cubit.update(
        latest.copyWith(
          name: _name.text.trim(),
          departs: _dates.start,
          nights: plan.nights,
          low: plan.low,
          high: plan.high,
        ),
      );
      if (saved && mounted) context.pop<void>();
      return;
    }
    final trip = Trip(
      id: newId(),
      name: _name.text.trim(),
      type: _type,
      departs: _dates.start,
      nights: plan.nights,
      low: plan.low,
      high: plan.high,
      luggage: _luggage,
      items: _items(),
      tasks: [
        for (final (title, before) in _tasks)
          PrepTask(id: newId(), title: title, daysBefore: before),
      ],
    );
    final saved = await cubit.add(trip);
    if (!saved || !mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => TripPage(tripId: trip.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.trip == null;
    final fromTemplate = widget.template != null;
    final trips = context.watch<TripCubit>().items;
    context.watch<GearCubit>();
    final preview = isNew ? _items() : const <PackItem>[];
    final skipped = isNew && !fromTemplate
        ? skippedItems(_plan, trips)
        : const <String>[];
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'New trip' : 'Edit trip')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            TextFormField(
              key: const ValueKey('tripName'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Trip name'),
            ),
            if (isNew && !fromTemplate) ...[
              const SizedBox(height: 16),
              ChoiceChips<String>(
                values: tripTypes,
                selected: _type,
                onSelected: (t) => setState(() {
                  _type = t;
                  _climate = _usualClimate(t);
                }),
              ),
            ],
            const SizedBox(height: 16),
            AppCard(
              onTap: _pickDates,
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${Fmt.dayMonth(_dates.start)} to '
                      '${Fmt.date(_dates.end)}, ${plural(_nights, 'night')}',
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
            SectionHeader(
              '${_climate.start.round()} to ${_climate.end.round()} °C',
              padding: const EdgeInsets.only(top: 20),
            ),
            RangeSlider(
              values: _climate,
              min: -20,
              max: 40,
              divisions: 60,
              onChanged: (v) => setState(() => _climate = v),
            ),
            if (isNew) ...[
              if (!fromTemplate) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ToggleChip(
                      label: 'Rain likely',
                      isOn: _expectsRain,
                      onChanged: (v) => setState(() => _expectsRain = v),
                    ),
                    for (final a in TripPlan.allActivities)
                      ToggleChip(
                        label: a,
                        isOn: _activities.contains(a),
                        onChanged: (v) => setState(
                          () => v ? _activities.add(a) : _activities.remove(a),
                        ),
                      ),
                  ],
                ),
              ],
              const SectionHeader('Bags'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final kind in LuggageKind.values)
                    ToggleChip(
                      label: kind.label,
                      isOn: _bags.contains(kind),
                      // At least one bag stays selected.
                      onChanged: _bags.length == 1 && _bags.contains(kind)
                          ? null
                          : (v) => setState(
                              () => v ? _bags.add(kind) : _bags.remove(kind),
                            ),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              ListPreview(items: preview, skipped: skipped),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _save,
              child: Text(isNew ? 'Create the list' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
