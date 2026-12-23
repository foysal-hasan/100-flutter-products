import 'package:railmate/core/core.dart';

import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';
import 'station_picker_page.dart';

/// Saves or edits a route the traveller takes often.
class RouteFormPage extends StatefulWidget {
  const RouteFormPage({super.key, this.route});

  final SavedRoute? route;

  @override
  State<RouteFormPage> createState() => _RouteFormPageState();
}

class _RouteFormPageState extends State<RouteFormPage> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.route?.name);
  late String _from =
      widget.route?.from ?? context.read<PreferencesCubit>().state.home;
  late String? _to = widget.route?.to;
  late int _minutes = widget.route?.minutes ?? 480;
  late final Set<int> _days = {
    ...widget.route?.days ?? const {1, 2, 3, 4, 5},
  };

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool isFrom}) async {
    final id = await context.push<String>(
      StationPickerPage(title: isFrom ? 'From where?' : 'Where to?'),
    );
    if (id != null && mounted) setState(() => isFrom ? _from = id : _to = id);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _minutes ~/ 60, minute: _minutes % 60),
    );
    if (picked != null && mounted) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  bool get _isReady => _to != null && _to != _from && _days.isNotEmpty;

  Future<void> _save() async {
    if (!_form.currentState!.validate() || !_isReady) return;
    final cubit = context.read<RouteCubit>();
    final route = SavedRoute(
      id: widget.route?.id ?? newId(),
      name: _name.text.trim(),
      from: _from,
      to: _to!,
      minutes: _minutes,
      days: {..._days},
    );
    final saved = widget.route == null
        ? await cubit.add(route)
        : await cubit.update(route);
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<RouteCubit>();
    final route = widget.route!;
    context
      ..undoable('${route.name} removed', () => cubit.add(route))
      ..pop<void>();
    await cubit.remove(route.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.route == null ? 'Save a route' : 'Edit route'),
      actions: [
        if (widget.route != null)
          IconButton(
            tooltip: 'Remove route',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        const SizedBox(width: 6),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          TextFormField(
            key: const ValueKey('routeName'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(
              labelText: 'Name',
              hintText: 'To work',
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                PickerTile(
                  icon: Icons.trip_origin_rounded,
                  label: 'From',
                  value: context.stationName(_from),
                  onTap: () => _pick(isFrom: true),
                ),
                const Divider(indent: 40),
                PickerTile(
                  icon: Icons.place_rounded,
                  label: 'To',
                  value: _to == null ? 'Choose' : context.stationName(_to!),
                  onTap: () => _pick(isFrom: false),
                ),
                const Divider(indent: 40),
                PickerTile(
                  icon: Icons.schedule_rounded,
                  label: 'Usually at',
                  value: clockOf(_minutes),
                  onTap: _pickTime,
                ),
              ],
            ),
          ),
          if (_to == _from)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Choose two different stations.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SectionHeader('On these days'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, name) in _dayNames.indexed)
                FilterChip(
                  label: Text(
                    name,
                    style: TextStyle(
                      color: _days.contains(i + 1)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _days.contains(i + 1),
                  onSelected: (on) => setState(
                    () => on ? _days.add(i + 1) : _days.remove(i + 1),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'We tell you when the train at that time is late.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: _isReady ? _save : null,
            child: const Text('Save route'),
          ),
        ],
      ),
    ),
  );
}
