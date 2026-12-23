import 'package:worldclock/core/core.dart';

import '../../domain/city.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/city_picker.dart';
import '../widgets/common.dart';
import 'meeting_form_page.dart';

/// Reads a wall-clock time from one city in another, on any date.
class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key, this.from});

  final City? from;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  late City _from = widget.from ?? context.read<PrefsCubit>().state.home;
  late City _to = _initialTarget();
  late DateTime _wall = _from.timeAt(DateTime.now().toUtc());

  City _initialTarget() {
    final home = context.read<PrefsCubit>().state.home;
    if (_from.id != home.id) return home;
    final cities = context.read<CollectionCubit<City>>().items;
    return cities.where((c) => c.id != home.id).firstOrNull ?? home;
  }

  void _swap() => setState(() {
    final instant = _from.toUtc(_wall);
    final previous = _from;
    _from = _to;
    _to = previous;
    _wall = _from.timeAt(instant);
  });

  String _comparison(int minutes) {
    if (minutes == 0) {
      return '${_to.name} and ${_from.name} share the same time on this date.';
    }
    final span = differenceLabel(minutes).substring(1);
    return '${_to.name} is $span ${minutes < 0 ? 'behind' : 'ahead of'} '
        '${_from.name} on this date.';
  }

  Future<void> _pick({required bool isFrom}) async {
    final city = await pickCity(context);
    if (city == null || !mounted) return;
    setState(() => isFrom ? _from = city : _to = city);
  }

  Future<void> _pickTime() async {
    final minute = await pickMinute(context, _wall.hour * 60 + _wall.minute);
    if (minute == null || !mounted) return;
    setState(
      () => _wall = DateTime.utc(_wall.year, _wall.month, _wall.day, 0, minute),
    );
  }

  Future<void> _pickDay() async {
    final day = await showDatePicker(
      context: context,
      initialDate: DateTime(_wall.year, _wall.month, _wall.day),
      firstDate: DateTime(_wall.year - 5),
      lastDate: DateTime(_wall.year + 5),
    );
    if (day == null || !mounted) return;
    setState(
      () => _wall = DateTime.utc(
        day.year,
        day.month,
        day.day,
        _wall.hour,
        _wall.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final instant = _from.toUtc(_wall);
    final target = _to.timeAt(instant);
    final isGap =
        _from.timeAt(instant).minute != _wall.minute ||
        _from.timeAt(instant).hour != _wall.hour;
    final others = [
      for (final city in context.watch<CollectionCubit<City>>().items)
        if (city.id != _from.id && city.id != _to.id) city,
    ]..sort((a, b) => a.offsetAt(instant).compareTo(b.offsetAt(instant)));
    final awake = [
      for (final p in context.watch<CollectionCubit<Person>>().items)
        if (p.cityId == _to.id) p,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Time converter')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _ConverterSide(
            city: _from,
            time: prefs.clock(_wall),
            date: Fmt.weekday(_wall),
            onCity: () => _pick(isFrom: true),
            onTime: _pickTime,
            onDate: _pickDay,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: IconButton.filled(
                tooltip: 'Swap cities',
                onPressed: _swap,
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
          ),
          _ConverterSide(
            city: _to,
            time: prefs.clock(target),
            date: Fmt.weekday(target),
            onCity: () => _pick(isFrom: false),
          ),
          const SizedBox(height: 14),
          Text(
            isGap
                ? 'Clocks skip this time in ${_from.name}, so the next valid '
                      'time is used.'
                : _comparison(_to.offsetAt(instant) - _from.offsetAt(instant)),
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (awake.isNotEmpty) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push<void>(
                MeetingFormPage(invitees: [for (final p in awake) p.id]),
              ),
              icon: const Icon(Icons.groups_outlined),
              label: Text('Plan with your ${_to.name} team'),
            ),
          ],
          if (others.isNotEmpty) ...[
            const SectionHeader('At that moment'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (final city in others)
                    FactRow(
                      city.name,
                      '${Fmt.pattern('EEE', city.timeAt(instant))} '
                      '${prefs.clock(city.timeAt(instant))}',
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

class _ConverterSide extends StatelessWidget {
  const _ConverterSide({
    required this.city,
    required this.time,
    required this.date,
    required this.onCity,
    this.onTime,
    this.onDate,
  });

  final City city;
  final String time;
  final String date;
  final VoidCallback onCity;

  /// Null makes the side read-only.
  final VoidCallback? onTime;
  final VoidCallback? onDate;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: onCity,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.expand_more_rounded, size: 20),
          label: Text(city.name, style: context.text.titleMedium),
        ),
        InkWell(
          onTap: onTime,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(
              time,
              style: context.text.displayMedium?.copyWith(
                color: onTime == null ? null : context.colors.tertiary,
              ),
            ),
          ),
        ),
        InkWell(
          onTap: onDate,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(date, style: context.text.bodyLarge),
                if (onDate != null) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.edit_calendar_outlined, size: 18),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
