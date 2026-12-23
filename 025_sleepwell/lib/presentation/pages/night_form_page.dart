import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/night_report.dart';

/// Logs a night, edits one, or completes a sleep-mode [draft].
class NightFormPage extends StatefulWidget {
  const NightFormPage({super.key, this.night, this.draft});

  final Night? night;

  /// Prefilled times from sleep mode. Saving ends the session.
  final Night? draft;

  @override
  State<NightFormPage> createState() => _NightFormPageState();
}

class _NightFormPageState extends State<NightFormPage> {
  late final Night? _source = widget.night ?? widget.draft;
  late DateTime _date = (_source?.wakeTime ?? DateTime.now()).dateOnly;
  late TimeOfDay _bed = TimeOfDay.fromDateTime(
    _source?.bedtime ?? DateTime(2026, 1, 1, 23),
  );
  late TimeOfDay _wake = TimeOfDay.fromDateTime(
    _source?.wakeTime ?? DateTime(2026, 1, 1, 7),
  );
  late int _quality = _source?.quality ?? 4;
  late double _latency = (_source?.latency ?? 15).toDouble();
  late int _awakenings = _source?.awakenings ?? 0;
  late double _awake = (_source?.awakeMinutes ?? 10).toDouble();
  late final Set<Factor> _factors = {...?_source?.factors};
  late final _note = TextEditingController(text: _source?.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Night get _value {
    final (bedtime, wakeTime) = resolveNight(
      _date,
      bedMinutes: _bed.hour * 60 + _bed.minute,
      wakeMinutes: _wake.hour * 60 + _wake.minute,
    );
    return Night(
      id: widget.night?.id ?? newId(),
      bedtime: bedtime,
      wakeTime: wakeTime,
      quality: _quality,
      latency: _latency.round(),
      awakenings: _awakenings,
      awakeMinutes: _awakenings == 0 ? 0 : _awake.round(),
      factors: [
        for (final f in Factor.values)
          if (_factors.contains(f)) f,
      ],
      note: _note.text.trim(),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime({required bool bed}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: bed ? _bed : _wake,
    );
    if (picked == null || !mounted) return;
    setState(() => bed ? _bed = picked : _wake = picked);
  }

  void _save() {
    final cubit = context.read<CollectionCubit<Night>>();
    final night = _value;
    final problem = nightProblem(
      night,
      nights: cubit.items,
      naps: context.read<CollectionCubit<Nap>>().items,
      now: DateTime.now(),
    );
    if (problem != null) {
      context.toast(problem);
      return;
    }
    widget.night == null ? cubit.add(night) : cubit.update(night);
    if (widget.draft != null) context.read<SleepSessionCubit>().stop();
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final night = _value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.draft != null
              ? 'Good morning'
              : widget.night == null
              ? 'Log sleep'
              : 'Edit night',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(hoursMinutes(night.asleep), style: context.text.displaySmall),
          Text(
            'Asleep, ${Fmt.percent(night.efficiency)} of your time in bed',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (icon, label, value, onTap) in [
                  (
                    Icons.event_rounded,
                    'Woke up on',
                    Fmt.weekday(_date),
                    _pickDate,
                  ),
                  (
                    Icons.bedtime_rounded,
                    'Went to bed',
                    Fmt.time(night.bedtime),
                    () => _pickTime(bed: true),
                  ),
                  (
                    Icons.wb_sunny_rounded,
                    'Woke up at',
                    Fmt.time(night.wakeTime),
                    () => _pickTime(bed: false),
                  ),
                ])
                  ListTile(
                    onTap: onTap,
                    leading: Icon(icon, color: context.colors.primary),
                    title: Text(label),
                    trailing: Text(value, style: context.text.titleMedium),
                  ),
              ],
            ),
          ),
          const SectionHeader('How did you sleep?'),
          Center(
            child: RatingStars(
              _quality.toDouble(),
              size: 44,
              onChanged: (v) => setState(() => _quality = v),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Fell asleep in ${_latency.round()} min',
            style: context.text.titleSmall,
          ),
          Slider(
            value: _latency,
            max: 120,
            divisions: 24,
            onChanged: (v) => setState(() => _latency = v),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Times you woke up',
                  style: context.text.titleSmall,
                ),
              ),
              QuantityStepper(
                value: _awakenings,
                min: 0,
                max: 12,
                onChanged: (v) => setState(() => _awakenings = v),
              ),
            ],
          ),
          if (_awakenings > 0) ...[
            const SizedBox(height: Gap.md),
            Text(
              'Awake for ${_awake.round()} min in total',
              style: context.text.titleSmall,
            ),
            Slider(
              value: _awake.clamp(0, 180),
              max: 180,
              divisions: 36,
              onChanged: (v) => setState(() => _awake = v),
            ),
          ],
          const SectionHeader('What was different?'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final factor in Factor.values)
                _FactorChip(
                  factor,
                  selected: _factors.contains(factor),
                  onChanged: (on) => setState(
                    () => on ? _factors.add(factor) : _factors.remove(factor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _note,
            maxLines: 3,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Anything worth remembering?',
            ),
          ),
          const SizedBox(height: Gap.md),
          FilledButton(onPressed: _save, child: const Text('Save night')),
        ],
      ),
    );
  }
}

class _FactorChip extends StatelessWidget {
  const _FactorChip(
    this.factor, {
    required this.selected,
    required this.onChanged,
  });

  final Factor factor;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tone = selected ? context.colors.onPrimary : context.colors.onSurface;
    return FilterChip(
      avatar: Icon(factorIcon(factor), size: 18, color: tone),
      label: Text(factor.label, style: TextStyle(color: tone)),
      selected: selected,
      onSelected: onChanged,
    );
  }
}
