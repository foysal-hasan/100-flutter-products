import 'package:calmspace/core/core.dart';

import '../../domain/breathing.dart';
import '../cubits/prefs_cubit.dart';

/// Creates or edits a custom breathing rhythm.
class PatternSheet extends StatefulWidget {
  const PatternSheet({super.key, this.pattern});

  final BreathPattern? pattern;

  @override
  State<PatternSheet> createState() => _PatternSheetState();
}

class _PatternSheetState extends State<PatternSheet> {
  late final _name = TextEditingController(text: widget.pattern?.label);
  late final _benefit = TextEditingController(text: widget.pattern?.benefit);
  late List<int> _seconds = widget.pattern?.seconds ?? const [4, 2, 6, 0];

  @override
  void dispose() {
    _name.dispose();
    _benefit.dispose();
    super.dispose();
  }

  void _save() {
    final problem = BreathPattern.problem(_name.text, _seconds);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final cubit = context.read<CollectionCubit<BreathPattern>>();
    final benefit = _benefit.text.trim();
    final value = BreathPattern(
      id: widget.pattern?.id ?? newId(),
      label: _name.text.trim(),
      benefit: benefit.isEmpty ? 'Your own rhythm' : benefit,
      seconds: _seconds,
      custom: true,
    );
    widget.pattern == null ? cubit.add(value) : cubit.update(value);
    context.pop<void>();
  }

  void _delete() {
    final pattern = widget.pattern!;
    final cubit = context.read<CollectionCubit<BreathPattern>>()
      ..remove(pattern.id);
    context
      ..pop<void>()
      ..undoToast('${pattern.label} deleted', () => cubit.add(pattern));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              widget.pattern == null ? 'New rhythm' : 'Edit rhythm',
              style: context.text.headlineSmall,
            ),
          ),
          if (widget.pattern != null)
            IconButton(
              tooltip: 'Delete rhythm',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _benefit,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'What is it for?'),
      ),
      const SizedBox(height: Gap.md),
      for (final phase in BreathPhase.values)
        Row(
          children: [
            Expanded(child: Text(phase.label, style: context.text.titleSmall)),
            Text(
              _seconds[phase.index] == 0
                  ? 'skip'
                  : '${_seconds[phase.index]} s',
            ),
            SizedBox(
              width: 180,
              child: Slider(
                value: _seconds[phase.index].toDouble(),
                max: BreathPattern.maxPhase.toDouble(),
                divisions: BreathPattern.maxPhase,
                onChanged: (v) => setState(
                  () => _seconds = [..._seconds]..[phase.index] = v.round(),
                ),
              ),
            ),
          ],
        ),
      if (_seconds[2] < _seconds[0])
        Text(
          'A longer breath out than in is usually more calming.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      const SizedBox(height: Gap.lg),
      FilledButton(onPressed: _save, child: const Text('Save rhythm')),
    ],
  );
}
