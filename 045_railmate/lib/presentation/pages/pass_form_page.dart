import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/journey.dart';
import '../../domain/pass.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';
import 'station_picker_page.dart';

/// Buys a season pass, or renews one from the day after it ends.
class PassFormPage extends StatefulWidget {
  const PassFormPage({super.key, this.renew});

  final RailPass? renew;

  @override
  State<PassFormPage> createState() => _PassFormPageState();
}

class _PassFormPageState extends State<PassFormPage> {
  late String _from =
      widget.renew?.from ?? context.read<PreferencesCubit>().state.home;
  late String? _to = widget.renew?.to;
  late PassKind _kind = widget.renew?.kind ?? PassKind.month;
  DateTime? _start;
  double _tripsPerWeek = 8;

  Future<void> _pick({required bool isFrom}) async {
    final id = await context.push<String>(
      StationPickerPage(title: isFrom ? 'First station' : 'Second station'),
    );
    if (id == null || !mounted) return;
    setState(() {
      isFrom ? _from = id : _to = id;
      _start = null;
    });
  }

  Future<void> _pickStart(DateTime earliest, DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: earliest,
      lastDate: DateTime(earliest.year, earliest.month, earliest.day + 60),
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  Future<void> _buy(DateTime start, int cents) async {
    final saved = await context.read<PassCubit>().add(
      RailPass(
        id: newId(),
        from: _from,
        to: _to!,
        kind: _kind,
        start: start,
        cents: cents,
      ),
    );
    if (!saved || !mounted) return;
    context
      ..toast('Your pass is in the wallet')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final to = _to;
    final isRoute = to != null && to != _from;
    final now = DateTime.now();
    final trains = context.watch<TrainCubit>().items;
    final sample = !isRoute
        ? null
        : planJourneys(
            trains,
            from: _from,
            to: to,
            date: DateTime(now.year, now.month, now.day + 1),
            limit: 1,
          ).firstOrNull;
    final single = sample == null
        ? null
        : fareCents(
            km: journeyKm(sample, context.watchStations()),
            type: FareType.offPeak,
          );
    final earliest = !isRoute
        ? now.dateOnly
        : earliestStart(context.watch<PassCubit>().items, _from, to, now);
    final start = _start != null && !_start!.isBefore(earliest)
        ? _start!
        : earliest;
    final cost = single == null ? null : passCents(_kind, single);
    final planned = (_tripsPerWeek * _kind.days / 7).round();
    final saving = single == null || cost == null ? 0 : single * planned - cost;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.renew == null ? 'Season pass' : 'Renew pass'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: cost == null ? null : () => _buy(start, cost),
            child: Text(
              cost == null ? 'Choose two stations' : 'Buy for ${price(cost)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                PickerTile(
                  icon: Icons.trip_origin_rounded,
                  label: 'Between',
                  value: context.stationName(_from),
                  onTap: () => _pick(isFrom: true),
                ),
                const Divider(indent: 40),
                PickerTile(
                  icon: Icons.place_rounded,
                  label: 'And',
                  value: to == null ? 'Choose' : context.stationName(to),
                  onTap: () => _pick(isFrom: false),
                ),
              ],
            ),
          ),
          if (to == _from)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Choose two different stations.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SectionHeader('Valid for'),
          RadioGroup<PassKind>(
            groupValue: _kind,
            onChanged: (k) => setState(() => _kind = k ?? _kind),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, kind) in PassKind.values.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    RadioListTile<PassKind>(
                      value: kind,
                      title: Text(kind.label),
                      subtitle: Text(
                        'Pays off from trip ${breakEvenTrips(kind)}',
                      ),
                      secondary: single == null
                          ? null
                          : Text(
                              price(passCents(kind, single)),
                              style: context.text.titleSmall,
                            ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SectionHeader('Starts'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: PickerTile(
              icon: Icons.event_rounded,
              label: earliest.isAfter(now.dateOnly)
                  ? 'Right after your current pass'
                  : 'First day',
              value: Fmt.pattern('EEE, d MMM y', start),
              onTap: () => _pickStart(earliest, start),
            ),
          ),
          if (single != null) ...[
            const SectionHeader('Is it worth it?'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_tripsPerWeek.round()} trips a week',
                    style: context.text.titleSmall,
                  ),
                  Slider(
                    value: _tripsPerWeek,
                    min: 1,
                    max: 14,
                    divisions: 13,
                    onChanged: (v) => setState(() => _tripsPerWeek = v),
                  ),
                  Text(
                    saving > 0
                        ? 'You save ${price(saving)} compared with '
                              '$planned single tickets.'
                        : saving == 0
                        ? 'It costs the same as single tickets.'
                        : 'Single tickets are ${price(-saving)} cheaper.',
                    style: context.text.titleMedium?.copyWith(
                      color: saving > 0 ? onTimeColor : lateColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
