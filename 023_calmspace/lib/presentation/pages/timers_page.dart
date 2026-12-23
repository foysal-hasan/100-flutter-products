import 'package:calmspace/core/core.dart';

import '../../domain/breathing.dart';
import '../../domain/practice_plan.dart';
import '../cubits/prefs_cubit.dart';
import 'player_page.dart';

/// Saved silent timers.
class TimersPage extends StatelessWidget {
  const TimersPage({super.key});

  void _delete(BuildContext context, TimerPreset preset) {
    final timers = context.read<CollectionCubit<TimerPreset>>()
      ..remove(preset.id);
    context.undoToast('${preset.name} deleted', () => timers.add(preset));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Silent timers')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.sheet<void>((_) => const _TimerSheet()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New timer'),
    ),
    body: CollectionView<TimerPreset>(
      empty: const EmptyState(
        icon: Icons.timer_outlined,
        title: 'No timers yet',
        message: 'Save a length and an interval, then sit without words.',
      ),
      builder: (context, timers) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          for (final timer in timers)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
                onTap: () => context.push<void>(
                  PlayerPage(plan: PracticePlan.timer(timer)),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      child: Text(
                        '${timer.minutes}',
                        style: context.text.displaySmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(timer.name, style: context.text.titleMedium),
                          Text(
                            timer.interval == 0
                                ? 'Silent throughout'
                                : 'Pulse every ${timer.interval} min',
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<VoidCallback>(
                      tooltip: 'Timer options',
                      onSelected: (action) => action(),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: () => context.sheet<void>(
                            (_) => _TimerSheet(preset: timer),
                          ),
                          child: const Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: () => _delete(context, timer),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _TimerSheet extends StatefulWidget {
  const _TimerSheet({this.preset});

  final TimerPreset? preset;

  @override
  State<_TimerSheet> createState() => _TimerSheetState();
}

class _TimerSheetState extends State<_TimerSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.preset?.name);
  late int _minutes = widget.preset?.minutes ?? 15;
  late int _interval = widget.preset?.interval ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final timers = context.read<CollectionCubit<TimerPreset>>();
    final value = TimerPreset(
      id: widget.preset?.id ?? newId(),
      name: _name.text.trim(),
      minutes: _minutes,
      interval: _interval,
    );
    widget.preset == null ? timers.add(value) : timers.update(value);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.preset == null ? 'New timer' : 'Edit timer',
          style: context.text.headlineSmall,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.lg),
        Text('$_minutes minutes', style: context.text.titleMedium),
        Slider(
          value: _minutes.toDouble(),
          min: 1,
          max: 60,
          divisions: 59,
          onChanged: (v) => setState(() {
            _minutes = v.round();
            if (_interval >= _minutes) _interval = 0;
          }),
        ),
        ChoiceChips<int>(
          values: [
            for (final i in const [0, 1, 2, 5, 10, 15])
              if (i < _minutes) i,
          ],
          selected: _interval,
          labelOf: (i) => i == 0 ? 'No pulse' : 'Every $i min',
          onSelected: (i) => setState(() => _interval = i),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save timer')),
      ],
    ),
  );
}
