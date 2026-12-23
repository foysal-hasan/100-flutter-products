import 'package:sleepwell/core/core.dart';

import '../../domain/schedule.dart';
import '../cubits/sleep_cubits.dart';
import 'sleep_mode_page.dart';
import '../widgets/moon.dart';

/// Tonight's wind-down checklist with a start time per step.
class RoutinePage extends StatelessWidget {
  const RoutinePage({super.key});

  void _toggle(BuildContext context, RoutineLog? log, String key, String step) {
    final logs = context.read<CollectionCubit<RoutineLog>>();
    final done = log?.done ?? const <String>[];
    final next = RoutineLog(
      id: key,
      done: done.contains(step)
          ? [
              for (final d in done)
                if (d != step) d,
            ]
          : [...done, step],
    );
    log == null ? logs.add(next) : logs.update(next);
  }

  void _reorder(
    BuildContext context,
    List<RoutineStep> steps,
    int from,
    int to,
  ) {
    final cubit = context.read<CollectionCubit<RoutineStep>>();
    final list = [...steps];
    list.insert(to, list.removeAt(from));
    for (final (i, step) in list.indexed) {
      if (step.position != i) cubit.update(step.at(i));
    }
  }

  void _goToBed(BuildContext context) {
    final session = context.read<SleepSessionCubit>();
    if (session.state == null) session.start();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const SleepModePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final steps = context.watchRoutine();
    final tonight = context.watchTonight();
    final key = dayKey(tonight.wake);
    final log = context.watch<CollectionCubit<RoutineLog>>().byId(key);
    final done = steps.where((s) => log?.done.contains(s.id) ?? false).length;
    final starts = <DateTime>[];
    var at = tonight.windDown;
    for (final step in steps) {
      starts.add(at);
      at = at.add(Duration(minutes: step.minutes));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wind down'),
        actions: [
          IconButton(
            tooltip: 'Add step',
            onPressed: () =>
                context.sheet<void>((_) => _StepSheet(position: steps.length)),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: steps.isEmpty
          ? EmptyState(
              icon: Icons.self_improvement_rounded,
              title: 'No steps yet',
              message:
                  'A few quiet habits tell your body that the day is over.',
              actionLabel: 'Add the first step',
              onAction: () =>
                  context.sheet<void>((_) => const _StepSheet(position: 0)),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              buildDefaultDragHandles: false,
              header: Padding(
                padding: const EdgeInsets.only(bottom: Gap.lg),
                child: AppCard(
                  child: Row(
                    children: [
                      ProgressRing(
                        value: done / steps.length,
                        size: 64,
                        thickness: 7,
                        color: context.amber,
                        child: Text(
                          '$done/${steps.length}',
                          style: context.text.titleSmall,
                        ),
                      ),
                      const SizedBox(width: Gap.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Start at ${Fmt.time(tonight.windDown)}',
                              style: context.text.titleLarge,
                            ),
                            Text(
                              'Lights out at ${Fmt.time(tonight.bedtime)}',
                              style: context.text.bodyMedium?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              itemCount: steps.length,
              onReorderItem: (from, to) => _reorder(context, steps, from, to),
              itemBuilder: (context, i) => _StepTile(
                key: ValueKey(steps[i].id),
                step: steps[i],
                index: i,
                start: starts[i],
                done: log?.done.contains(steps[i].id) ?? false,
                onToggle: () => _toggle(context, log, key, steps[i].id),
              ),
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => _goToBed(context),
          child: const Text('Go to bed'),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    super.key,
    required this.step,
    required this.index,
    required this.start,
    required this.done,
    required this.onToggle,
  });

  final RoutineStep step;
  final int index;
  final DateTime start;
  final bool done;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
      onTap: () =>
          context.sheet<void>((_) => _StepSheet(position: index, step: step)),
      child: Row(
        children: [
          Checkbox(
            value: done,
            shape: const CircleBorder(),
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: context.text.titleSmall?.copyWith(
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? context.colors.onSurfaceVariant : null,
                    ),
                  ),
                  Text(
                    '${Fmt.time(start)} · ${step.minutes} min',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ReorderableDragStartListener(
            index: index,
            child: Icon(
              Icons.drag_handle_rounded,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}

class _StepSheet extends StatefulWidget {
  const _StepSheet({required this.position, this.step});

  final int position;
  final RoutineStep? step;

  @override
  State<_StepSheet> createState() => _StepSheetState();
}

class _StepSheetState extends State<_StepSheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.step?.title);
  late double _minutes = (widget.step?.minutes ?? 10).toDouble();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<RoutineStep>>();
    final step = RoutineStep(
      id: widget.step?.id ?? newId(),
      title: _title.text.trim(),
      minutes: _minutes.round(),
      position: widget.position,
    );
    widget.step == null ? cubit.add(step) : cubit.update(step);
    context.pop<void>();
  }

  void _delete() {
    final step = widget.step!;
    final cubit = context.read<CollectionCubit<RoutineStep>>()..remove(step.id);
    context
      ..pop<void>()
      ..undoToast('Step removed', () => cubit.add(step));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.step == null ? 'New step' : 'Edit step',
                style: context.text.titleLarge,
              ),
            ),
            if (widget.step != null)
              IconButton(
                tooltip: 'Remove step',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _title,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What will you do?'),
        ),
        const SizedBox(height: Gap.lg),
        Text('${_minutes.round()} min', style: context.text.titleMedium),
        Slider(
          value: _minutes.clamp(1, 60),
          min: 1,
          max: 60,
          divisions: 59,
          onChanged: (v) => setState(() => _minutes = v),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _save, child: const Text('Save step')),
      ],
    ),
  );
}
