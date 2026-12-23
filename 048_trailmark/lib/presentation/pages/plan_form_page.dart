import 'package:trailmark/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/daylight_card.dart';
import '../widgets/trail_card.dart';

/// Creates or edits a planned hike with a live daylight check.
class PlanFormPage extends StatefulWidget {
  const PlanFormPage({super.key, this.trailId, this.existing});

  final String? trailId;
  final PlannedHike? existing;

  @override
  State<PlanFormPage> createState() => _PlanFormPageState();
}

class _PlanFormPageState extends State<PlanFormPage> {
  late String? _trailId = widget.existing?.trailId ?? widget.trailId;
  late DateTime _start = widget.existing?.start ?? _freeSaturday();
  late int _people = widget.existing?.people ?? 1;
  late final _note = TextEditingController(text: widget.existing?.note);

  /// The next Saturday morning without a plan.
  DateTime _freeSaturday() {
    final now = DateTime.now();
    final days = (DateTime.saturday - now.weekday + 6) % 7 + 1;
    final plans = context.read<CollectionCubit<PlannedHike>>().items;
    var day = DateTime(now.year, now.month, now.day + days, 9, 30);
    while (plans.any((p) => p.start.isSameDay(day))) {
      day = DateTime(day.year, day.month, day.day + 7, 9, 30);
    }
    return day;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTrail() async {
    final id = await context.sheet<String>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose a trail', style: context.text.titleLarge),
          const SizedBox(height: 8),
          for (final t in context.read<CollectionCubit<Trail>>().items)
            TrailRow(t, onTap: () => context.pop(t.id)),
        ],
      ),
    );
    if (id != null && mounted) setState(() => _trailId = id);
  }

  Future<void> _pickDate() async {
    final today = DateTime.now().dateOnly;
    final date = await showDatePicker(
      context: context,
      initialDate: _start.isBefore(today) ? today : _start,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (date != null && mounted) {
      setState(
        () => _start = DateTime(
          date.year,
          date.month,
          date.day,
          _start.hour,
          _start.minute,
        ),
      );
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time != null && mounted) {
      setState(
        () => _start = DateTime(
          _start.year,
          _start.month,
          _start.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<PlannedHike>>();
    final plan = PlannedHike(
      id: widget.existing?.id ?? newId(),
      trailId: _trailId!,
      start: _start,
      people: _people,
      note: _note.text.trim(),
      packed: widget.existing?.packed ?? const [],
    );
    final saved = widget.existing == null
        ? await cubit.add(plan)
        : await cubit.update(plan);
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('Planned for ${Fmt.weekday(_start)}');
  }

  @override
  Widget build(BuildContext context) {
    final trail = context.watch<CollectionCubit<Trail>>().byId(_trailId ?? '');
    final settings = context.watch<SettingsCubit>().state;
    final problem = PlannedHike.validate(
      _start,
      now: DateTime.now(),
      existing: context.watch<CollectionCubit<PlannedHike>>().items,
      ignoreId: widget.existing?.id,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Plan a hike' : 'Change plan'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: trail == null || problem != null ? null : _save,
            child: Text(trail == null ? 'Choose a trail' : 'Save plan'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            onTap: _pickTrail,
            child: trail == null
                ? const RowTile(
                    leading: IconBadge(Icons.terrain_rounded),
                    title: 'Which trail?',
                    subtitle: 'Tap to choose',
                    trailing: Icon(Icons.expand_more_rounded),
                  )
                : TrailRow(
                    trail,
                    onTap: _pickTrail,
                    trailing: const Icon(Icons.expand_more_rounded),
                  ),
          ),
          const SectionHeader('When'),
          Row(
            spacing: 10,
            children: [
              Expanded(
                flex: 3,
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded, size: 18),
                  label: Text(Fmt.weekday(_start)),
                ),
              ),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_rounded, size: 18),
                  label: Text(Fmt.time(_start)),
                ),
              ),
            ],
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                problem,
                style: TextStyle(color: context.colors.error),
              ),
            ),
          if (trail != null) ...[
            const SizedBox(height: Gap.md),
            DaylightCard(
              trail: trail,
              start: _start,
              pace: settings.pace,
              margin: settings.margin,
              onUseLatest: (latest) => setState(() => _start = latest),
            ),
          ],
          const SectionHeader('Who and what'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: RowTile(
              leading: const IconBadge(Icons.group_outlined),
              title: 'People',
              subtitle: 'Sets how much water to pack',
              trailing: QuantityStepper(
                value: _people,
                max: 12,
                onChanged: (v) => setState(() => _people = v),
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          TextField(
            controller: _note,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'Meeting point, lift share',
            ),
          ),
        ],
      ),
    );
  }
}
