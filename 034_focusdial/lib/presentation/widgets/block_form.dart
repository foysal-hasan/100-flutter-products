import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/plan.dart';
import 'visuals.dart';

/// Books a task for a day, or edits a booked block.
class BlockForm extends StatefulWidget {
  const BlockForm({super.key, required this.day, this.block, this.taskId});

  final DateTime day;
  final PlanBlock? block;
  final String? taskId;

  @override
  State<BlockForm> createState() => _BlockFormState();
}

class _BlockFormState extends State<BlockForm> {
  final _form = GlobalKey<FormState>();
  late final CollectionCubit<PlanBlock> _plan = context.read();
  late String? _taskId = widget.block?.taskId ?? widget.taskId;
  late String _presetId = _initialPreset();
  late int _rounds = widget.block?.rounds ?? 2;
  late int _start = widget.block?.start ?? _suggestStart();

  List<TimerPreset> get _presets => context
      .read<CollectionCubit<TimerPreset>>()
      .items
      .where((p) => !p.openEnded)
      .toList();

  TimerPreset get _preset =>
      _presets.where((p) => p.id == _presetId).firstOrNull ??
      TimerPreset.classic;

  int get _length => _preset.lengthOf(_rounds);

  String _initialPreset() {
    final wanted = widget.block?.presetId;
    if (_presets.any((p) => p.id == wanted)) return wanted!;
    return _presets.firstOrNull?.id ?? TimerPreset.classic.id;
  }

  /// The next free slot, from now on for today and from nine otherwise.
  int _suggestStart() {
    final now = DateTime.now();
    final from = widget.day.isSameDay(now)
        ? now.hour * 60 + now.minute
        : 9 * 60;
    return nextFreeStart(blocksOn(_plan.items, widget.day), _length, from) ??
        9 * 60;
  }

  PlanBlock _block() => PlanBlock(
    id: widget.block?.id ?? newId(),
    day: widget.day.dateOnly,
    start: _start,
    rounds: _rounds,
    length: _length,
    taskId: _taskId ?? '',
    presetId: _preset.id,
  );

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start ~/ 60, minute: _start % 60),
    );
    if (picked != null && mounted) {
      setState(() => _start = picked.hour * 60 + picked.minute);
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final block = _block();
    widget.block == null ? _plan.add(block) : _plan.update(block);
    context.pop<void>();
  }

  void _delete() {
    final block = widget.block!;
    _plan.remove(block.id);
    context
      ..undoToast('Block removed', () => _plan.add(block))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context
        .watch<CollectionCubit<FocusTask>>()
        .state
        .items
        .where((t) => !t.done || t.id == _taskId)
        .toList();
    final block = _block();
    final clash = findOverlap(block, _plan.items);
    final clashTask = clash == null
        ? null
        : context.read<CollectionCubit<FocusTask>>().byId(clash.taskId);
    final tooLate = block.end > minutesPerDay;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.block == null ? 'Book time' : 'Edit block',
                  style: context.text.titleLarge,
                ),
              ),
              Text(
                Fmt.weekday(widget.day),
                style: context.text.bodyMedium?.copyWith(color: context.muted),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          DropdownButtonFormField<String>(
            initialValue: tasks.any((t) => t.id == _taskId) ? _taskId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Task'),
            validator: (v) => v == null ? 'Choose a task' : null,
            items: [
              for (final task in tasks)
                DropdownMenuItem(value: task.id, child: Text(task.title)),
            ],
            onChanged: (id) => _taskId = id,
          ),
          const FieldLabel('Rhythm'),
          ChoiceChips<String>(
            values: [for (final p in _presets) p.id],
            selected: _presetId,
            labelOf: (id) => _presets.firstWhere((p) => p.id == id).name,
            onSelected: (id) => setState(() => _presetId = id),
          ),
          const SizedBox(height: Gap.lg),
          Row(
            children: [
              Expanded(child: Text('Rounds', style: context.text.bodyLarge)),
              QuantityStepper(
                value: _rounds,
                max: 12,
                onChanged: (v) => setState(() => _rounds = v),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          OutlinedButton.icon(
            onPressed: _pickStart,
            icon: const Icon(Icons.schedule_rounded, size: 20),
            label: Text(
              '${formatClock(_start)} to ${formatClock(block.end)}  ·  ${formatMinutes(_length)}',
            ),
          ),
          if (clash != null || tooLate)
            Padding(
              padding: const EdgeInsets.only(top: Gap.md),
              child: Text(
                tooLate
                    ? 'This runs past midnight. Start earlier or do fewer rounds.'
                    : 'Overlaps ${clashTask?.title ?? 'another block'} at ${formatClock(clash!.start)}.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SizedBox(height: Gap.xl),
          Row(
            children: [
              if (widget.block != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _delete,
                    child: const Text('Remove'),
                  ),
                ),
                const SizedBox(width: Gap.md),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: clash != null || tooLate ? null : _save,
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
