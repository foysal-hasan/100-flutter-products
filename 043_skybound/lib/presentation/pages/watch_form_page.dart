import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/fares.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import '../widgets/rows.dart';
import 'airport_page.dart';
import 'fare_calendar_page.dart';

/// Edits the target price of a watch and pops with it.
class TargetSheet extends StatefulWidget {
  const TargetSheet({super.key, required this.initial});

  final int initial;

  @override
  State<TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<TargetSheet> {
  final _form = GlobalKey<FormState>();
  late final _target = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      context.pop(double.parse(_target.text).round());
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Target price', style: context.text.titleLarge),
        TextFormField(
          controller: _target,
          autofocus: true,
          keyboardType: TextInputType.number,
          validator: Validators.number(min: 1, max: 100000),
          onFieldSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            prefixText: r'$ ',
            helperText: 'We alert you at or below this price.',
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Save target')),
      ],
    ),
  );
}

/// Creates a watch and pops with it.
class WatchFormPage extends StatefulWidget {
  const WatchFormPage({super.key});

  @override
  State<WatchFormPage> createState() => _WatchFormPageState();
}

class _WatchFormPageState extends State<WatchFormPage> {
  late String _from = context.read<PreferencesCubit>().state.home;
  String? _to;
  DateTime? _date;
  double _drop = 0.10;

  Future<String?> _pickAirport(String title) =>
      context.push<String>(AirportPage(title: title));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isRoute = _to != null && _to != _from;
    final fare = !isRoute || _date == null
        ? null
        : cheapestOn(
            context.watch<FlightCubit>().items,
            from: _from,
            to: _to!,
            date: _date!,
            today: now,
          );
    final target = fare == null ? null : (fare * (1 - _drop)).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Watch a route')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          PickerTile(
            icon: Icons.flight_takeoff_rounded,
            label: 'From',
            value: Airport.of(_from).city,
            onTap: () async {
              final code = await _pickAirport('From where?');
              if (code != null && mounted) setState(() => _from = code);
            },
          ),
          const SizedBox(height: 10),
          PickerTile(
            icon: Icons.flight_land_rounded,
            label: 'To',
            value: _to == null ? 'Choose' : Airport.of(_to!).city,
            onTap: () async {
              final code = await _pickAirport('Where to?');
              if (code != null && mounted) setState(() => _to = code);
            },
          ),
          const SizedBox(height: 10),
          PickerTile(
            icon: Icons.calendar_today_rounded,
            label: 'Travel date',
            value: _date == null
                ? isRoute
                      ? 'Choose'
                      : 'Choose the cities first'
                : Fmt.pattern('EEE, d MMM y', _date!),
            onTap: !isRoute
                ? null
                : () async {
                    final date = await context.push<DateTime>(
                      FareCalendarPage(from: _from, to: _to!, selected: _date),
                    );
                    if (date != null && mounted) setState(() => _date = date);
                  },
          ),
          if (_to == _from)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Choose two different cities.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          if (fare != null) ...[
            SectionHeader('${dollars(fare)} today'),
            ChoiceChips<double>(
              values: const [0.05, 0.10, 0.15, 0.20],
              selected: _drop,
              labelOf: (d) => '${Fmt.percent(d)} less',
              onSelected: (d) => setState(() => _drop = d),
            ),
            const SizedBox(height: 12),
            Text('We alert you at ${dollars(target!)} or below.'),
          ],
          const SizedBox(height: 28),
          FilledButton(
            onPressed: fare == null
                ? null
                : () => context.pop(
                    FareWatch(
                      id: newId(),
                      from: _from,
                      to: _to!,
                      date: _date!,
                      target: target!,
                      startPrice: fare,
                    ),
                  ),
            child: const Text('Start watching'),
          ),
        ],
      ),
    );
  }
}
